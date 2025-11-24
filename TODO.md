# TODO: Login and Registration API Integration with Shared Preferences

## Steps:

1. Update ApiService (lib/services/api_service.dart)
   - Add static register method accepting username and password.
   - Implement call to external REST API for registration (currently mock or to be replaced).
   - Optionally update login method if API details available.

2. Create Registration Screen (lib/screens/register_screen.dart)
   - UI with fields: username and password.
   - Add 'Register' button to trigger ApiService.register.
   - On success, save token and user data to shared_preferences.
   - Navigate to HomeScreen or LoginScreen after registration.

3. Update Navigation Flow
   - Add link on login screen to navigate to registration screen.
   - Add navigation back from registration to login screen.

4. Testing
   - Test login and registration flows end-to-end to ensure saving token and user session.

---

User confirmed registration fields as username and password only, no extra fields needed.
