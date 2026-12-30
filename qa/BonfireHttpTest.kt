package com.github.damontecres.wholphin.dragon

import com.sun.net.httpserver.HttpServer
import kotlinx.coroutines.runBlocking
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import okhttp3.OkHttpClient
import org.jellyfin.sdk.model.ClientInfo
import org.jellyfin.sdk.model.DeviceInfo
import org.junit.Assert.*
import org.junit.Test
import java.net.InetSocketAddress
import java.util.UUID
import java.util.concurrent.CopyOnWriteArrayList

/** Exercises the production client via real HTTP against fixtures derived from Bonfire v2.1.4.
 * No Jellyfin server, personal credentials, or Android device required.
 */
class BonfireHttpTest {
    private val masterId = "8e3cdfa5-79a8-4bb9-bd9a-0e96b7dc974a"
    private val profileId = "76cdfa5a-79a8-4bb9-bd9a-0e96b7dc974b"
    private val profiles = """[
       {"ProfileUserId":"$masterId","ProfileName":"Master","RequiresPin":true,"HasPin":true,"IsMaster":true,"LockoutMinutes":5},
       {"ProfileUserId":"${profileId.replace("-", "")}","ProfileName":"Family","RequiresPin":false,"HasPin":false,"ProfileImage":null,"AvatarInitial":"F","AvatarColor":"#805487","IsMaster":false}
    ]"""
    private data class Call(val method: String, val path: String, val query: String?, val auth: String?, val body: String)
    private data class Reply(val status: Int = 200, val body: String = "{}")
    private fun withServer(handler: (Call) -> Reply, block: suspend (BonfireApi, String, List<Call>) -> Unit) {
        val calls = CopyOnWriteArrayList<Call>()
        val server = HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0)
        server.createContext("/") { exchange ->
            val call = Call(
                exchange.requestMethod, exchange.requestURI.path, exchange.requestURI.rawQuery,
                exchange.requestHeaders.getFirst("Authorization"),
                exchange.requestBody.bufferedReader().use { it.readText() },
            )
            calls.add(call)
            val reply = handler(call)
            val bytes = reply.body.toByteArray(Charsets.UTF_8)
            exchange.responseHeaders.set("Content-Type", "application/json")
            exchange.sendResponseHeaders(reply.status, bytes.size.toLong())
            exchange.responseBody.use { it.write(bytes) }
            exchange.close()
        }
        server.start()
        val http = OkHttpClient()
        try {
            val api = BonfireApi(http, ClientInfo(name = "Dragon TV QA", version = "0.1.0-alpha02"), DeviceInfo(id = "qa-device", name = "QA TV"))
            runBlocking { block(api, "http://127.0.0.1:${server.address.port}/jellyfin", calls) }
        } finally {
            server.stop(0)
            http.connectionPool.evictAll()
            http.dispatcher.executorService.shutdown()
        }
    }

    @Test
    fun fullSwitchSequenceUsingActualHttp() {
        withServer({ call ->
            when (call.path) {
                "/jellyfin/plugins/profiles/info" -> Reply(body = """{"ApiVersion":2,"Disabled":false,"Features":{"ClientProfileList":true}}""")
                "/jellyfin/plugins/profiles/list" -> Reply(body = profiles)
                "/jellyfin/plugins/profiles/switch" -> Reply(body = """{"ActiveProfileToken":"new-qa-token","JellyfinUserId":"$masterId","LibraryArtwork":[]}""")
                "/jellyfin/Sessions/Logout" -> Reply()
                else -> Reply(404)
            }
        }) { api, url, calls ->
            assertTrue(api.enabled(url))
            val items = api.list(url, "old-qa-token")
            assertEquals(2, items.size)
            assertTrue(items[0].requiresPin)
            assertFalse(items[1].requiresPin)
            assertEquals(UUID.fromString(profileId), items[1].id)
            val switched = api.switch(url, "old-qa-token", items[0].id, "1234")
            assertEquals("new-qa-token", switched.activeProfileToken)
            api.logout(url, "old-qa-token")
            api.list(url, switched.activeProfileToken)
            assertEquals(listOf("GET","GET","POST","POST","GET"), calls.map { it.method })
            assertNull(calls[0].auth)
            assertTrue(calls[1].auth!!.contains("old-qa-token"))
            assertTrue(calls[2].auth!!.contains("qa-device"))
            assertTrue(calls[2].auth!!.contains("Dragon"))
            val body = BonfireApi.json.parseToJsonElement(calls[2].body).jsonObject
            assertEquals(masterId, body.getValue("profileId").jsonPrimitive.content)
            assertEquals("1234", body.getValue("pin").jsonPrimitive.content)
            assertFalse(body["endPreviousSession"]?.jsonPrimitive?.content == "true")
            assertTrue(calls[3].auth!!.contains("old-qa-token"))
            assertTrue(calls[4].auth!!.contains("new-qa-token"))
            assertTrue(calls.all { it.query == null })
        }
    }

    @Test
    fun wrongPinAndExpiredSessionAreNotSuccessfulSwitches() {
        withServer({ call ->
            if (call.path.endsWith("/switch")) Reply(400, """{"message":"Invalid PIN code."}""") else Reply(401)
        }) { api, url, calls ->
            val invalid = runCatching { api.switch(url, "qa-token", UUID.fromString(masterId), "0000") }.exceptionOrNull()
            assertTrue(invalid is BonfireException)
            assertEquals(400, (invalid as BonfireException).status)
            val expired = runCatching { api.list(url, "qa-token") }.exceptionOrNull()
            assertTrue(expired is BonfireException)
            assertEquals(401, (expired as BonfireException).status)
            assertEquals(2, calls.size)
        }
    }

    @Test
    fun noBonfireAndDisabledBonfireAreBothDetected() {
        withServer({ Reply(404) }) { api, url, _ -> assertFalse(api.enabled(url)) }
        withServer({ Reply(body = """{"ApiVersion":2,"Disabled":true}""") }) { api, url, _ -> assertFalse(api.enabled(url)) }
    }

    @Test
    fun invalidSwitchResponseAndMissingPinFlagFailClosed() {
        withServer({ call ->
            if (call.path.endsWith("/list"))
                Reply(body = """[{"ProfileUserId":"$masterId","ProfileName":"Master"}]""")
            else Reply(body = """{"ActiveProfileToken":"wrong-qa-token","JellyfinUserId":"$profileId"}""")
        }) { api, url, _ ->
            val listError = runCatching { api.list(url, "qa-token") }.exceptionOrNull()
            assertTrue(listError is BonfireContractException)
            val switchError = runCatching { api.switch(url, "qa-token", UUID.fromString(masterId), "1234") }.exceptionOrNull()
            assertTrue(switchError is BonfireContractException)
            assertFalse(switchError.toString().contains("wrong-qa-token"))
        }
    }
}
