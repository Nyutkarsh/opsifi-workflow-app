package com.opsifipunch.data.api

import com.opsifipunch.data.models.AttendanceRequest
import com.opsifipunch.data.models.AttendanceUser
import com.opsifipunch.data.models.LoginRequest
import com.opsifipunch.data.models.LoginResponse
import com.opsifipunch.data.models.RegisterUserRequest
import com.opsifipunch.data.models.RegisterUserResponse
import com.opsifipunch.data.models.UserDetailsResponse
import com.opsifipunch.data.models.UserListResponse
import retrofit2.Response
import retrofit2.http.*

interface ApiService {
    
    @POST("/api/auth/login")
    suspend fun login(@Body request: LoginRequest): Response<LoginResponse>
    
    @GET("/api/user/user/employee-details")
    suspend fun getUserDetails(@Header("Authorization") token: String): Response<UserDetailsResponse>
    
    @GET("/api/user/user/list")
    suspend fun getUsersList(
        @Header("Authorization") token: String,
        @Query("page") page: Int = 1,
        @Query("pageSize") pageSize: Int = 10,
        @Query("search") search: String = "",
        @Query("userType") userType: String = ""
    ): Response<UserListResponse>
    
    @GET("/api/checkIn/user/all")
    suspend fun getUsersAttendance(
        @Header("Authorization") token: String
    ): Response<List<AttendanceUser>>
    
    @GET("/api/checkIn/attendance/users-between")
    suspend fun getCheckedInUsersBetween(
        @Header("Authorization") token: String,
        @Query("startDate") startDate: String,
        @Query("endDate") endDate: String
    ): Response<List<com.opsifipunch.data.models.CheckedInUser>>
    
    @POST("/api/checkIn/user/register-user")
    suspend fun registerUserToAttendance(
        @Header("Authorization") token: String,
        @Body request: RegisterUserRequest
    ): Response<String>
    
    @POST("/api/user/user/checkin/create")
    suspend fun createCheckinUser(
        @Header("Authorization") token: String,
        @Body request: Map<String, String>
    ): Response<Map<String, Any>>
    
    @POST("/api/checkIn/attendance/mark")
    suspend fun markAttendance(
        @Header("Authorization") token: String,
        @Body request: AttendanceRequest
    ): Response<String>
    
    @POST("/api/checkIn/userDetail/upload-face-print")
    suspend fun getSignedUrls(
        @Header("Authorization") token: String,
        @Body request: List<com.opsifipunch.data.models.FaceUploadRequest>
    ): Response<List<com.opsifipunch.data.models.FaceUploadResponse>>
    
    @POST("/api/checkIn/userDetail/save-urls-face-print")
    suspend fun saveFacePrintUrls(
        @Header("Authorization") token: String,
        @Body request: com.opsifipunch.data.models.SaveFacePrintRequest
    ): Response<Any>
    
    @GET
    suspend fun get(@Url url: String): Response<Any>
    
    @POST
    suspend fun post(
        @Url url: String,
        @Body body: Any
    ): Response<Any>
    
    @PATCH
    suspend fun patch(
        @Url url: String,
        @Body body: Any
    ): Response<Any>
    
    @DELETE
    suspend fun delete(@Url url: String): Response<Any>
    
    @PUT
    suspend fun uploadImage(
        @Url url: String,
        @Body imageData: okhttp3.RequestBody
    ): Response<Void>
}
