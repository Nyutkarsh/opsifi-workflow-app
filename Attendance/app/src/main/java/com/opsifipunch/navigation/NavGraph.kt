package com.opsifipunch.navigation

import androidx.compose.runtime.Composable
import androidx.compose.ui.platform.LocalContext
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.navArgument
import com.opsifipunch.ui.screens.*
import com.opsifipunch.utils.PreferenceManager
import com.opsifipunch.utils.UserManager

// Navigation Routes
sealed class Screen(val route: String) {
    object Splash : Screen("splash")
    object Login : Screen("login")
    object Dashboard : Screen("dashboard")
    object AddUser : Screen("add_user")
    object FaceScanner : Screen("face_scanner")
    object UsersList : Screen("users_list")
    object UpdateUser : Screen("update_user/{userId}/{userName}")
    
    // Legacy
    object Home : Screen("home")
}

@Composable
fun NavGraph(navController: NavHostController) {
    val context = LocalContext.current
    
    NavHost(
        navController = navController,
        startDestination = Screen.Splash.route
    ) {
        // Splash Screen
        composable(route = Screen.Splash.route) {
            SplashScreen(
                onNavigateToLogin = {
                    navController.navigate(Screen.Login.route) {
                        popUpTo(Screen.Splash.route) { inclusive = true }
                    }
                },
                onNavigateToDashboard = {
                    navController.navigate(Screen.Dashboard.route) {
                        popUpTo(Screen.Splash.route) { inclusive = true }
                    }
                }
            )
        }
        
        // Login Screen
        composable(route = Screen.Login.route) {
            LoginScreen(
                onLoginSuccess = {
                    navController.navigate(Screen.Dashboard.route) {
                        popUpTo(Screen.Login.route) { inclusive = true }
                    }
                }
            )
        }
        
        // Dashboard Screen
        composable(route = Screen.Dashboard.route) {
            DashboardScreen(
                onNavigateToAddUser = {
                    navController.navigate(Screen.AddUser.route)
                },
                onNavigateToFaceScanner = {
                    navController.navigate(Screen.FaceScanner.route)
                },
                onNavigateToUsersList = {
                    navController.navigate(Screen.UsersList.route)
                },
                onLogout = {
                    // Clear all user data and session
                    PreferenceManager.getInstance(context).logout()
                    UserManager.clearUserData()
                    
                    // Navigate to login screen
                    navController.navigate(Screen.Login.route) {
                        popUpTo(0) { inclusive = true }
                        launchSingleTop = true
                    }
                }
            )
        }
        
        // Add User Screen
        composable(route = Screen.AddUser.route) {
            AddUserScreenNew(
                onUserAdded = {
                    navController.popBackStack()
                },
                onBack = {
                    navController.popBackStack()
                },
                onNavigateToUpdateUser = { userId, userName, fullName, email ->
                    // Navigate to UpdateUserScreen with the newly created user's data
                    navController.navigate("update_user/${userId}/${userName}")
                }
            )
        }
        
        // Face Scanner Screen
        composable(route = Screen.FaceScanner.route) {
            FaceScannerScreenNew(
                onBack = {
                    navController.popBackStack()
                }
            )
        }
        
        // Users List Screen
        composable(route = Screen.UsersList.route) {
            UsersListScreen(
                onBack = {
                    navController.popBackStack()
                },
                onLogout = {
                    // Clear all user data and session
                    PreferenceManager.getInstance(context).logout()
                    UserManager.clearUserData()
                    
                    // Navigate to login screen
                    navController.navigate(Screen.Login.route) {
                        popUpTo(0) { inclusive = true }
                        launchSingleTop = true
                    }
                },
                onNavigateToUpdateUser = { apiUser ->
                    navController.navigate("update_user/${apiUser.user_id}/${apiUser.username}")
                }
            )
        }
        
        // Update User Screen
        composable(
            route = "update_user/{userId}/{userName}",
            arguments = listOf(
                navArgument("userId") { type = NavType.StringType },
                navArgument("userName") { type = NavType.StringType }
            )
        ) { backStackEntry ->
            val userId = backStackEntry.arguments?.getString("userId") ?: ""
            val userName = backStackEntry.arguments?.getString("userName") ?: ""
            
            // Create minimal ApiUser for UpdateUserScreen (we'll get full data from API inside the screen)
            val apiUser = com.opsifipunch.data.models.ApiUser(
                user_id = userId,
                username = userName,
                name = userName, // temporary, will be loaded properly in screen
                image = null,
                unique_id = 0,
                email = "",
                phone_code = 0,
                mobile = "",
                store_id = 0,
                head_office_id = 0,
                manager_id = 0,
                supervisor_id = 0,
                department_id = 0,
                login_type = 0,
                multi_zone = 0,
                user_type = "",
                otp = null,
                otp_verify = 0,
                gender = 0,
                address = null,
                latitude = null,
                longitude = null,
                zipcode = null,
                profile_complete = 0,
                active_flag = 0,
                approve_flag = 0,
                language_id = 0,
                notification_status = 0,
                password_temp = null,
                password_temp_time = null,
                landmark = null,
                created_by = 0,
                primary_status = 0,
                delete_flag = 0,
                delete_reason = null,
                createtime = null,
                updatetime = null,
                mysqltime = "",
                isSuper = 0,
                userRolePermission = null,
                businessUserCategory = null,
                profileImage = null,
                role = "Member"
            )
            
            UpdateUserScreen(
                apiUser = apiUser,
                onUserUpdated = {
                    navController.popBackStack()
                },
                onBack = {
                    navController.popBackStack()
                }
            )
        }
        
        // Legacy Home Screen (kept for compatibility)
        composable(route = Screen.Home.route) {
            HomeScreen()
        }
    }
}