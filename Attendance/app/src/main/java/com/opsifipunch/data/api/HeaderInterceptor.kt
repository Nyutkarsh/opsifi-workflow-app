package com.opsifipunch.data.api

import okhttp3.Interceptor
import okhttp3.Response

class HeaderInterceptor : Interceptor {
    override fun intercept(chain: Interceptor.Chain): Response {
        val originalRequest = chain.request()
        val requestWithHeaders = originalRequest.newBuilder()
            .addHeader("x-getway-pass", "12345678")
            .build()
        return chain.proceed(requestWithHeaders)
    }
}
