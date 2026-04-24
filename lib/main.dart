import "package:flutter/material.dart";

import "core/api_client.dart";
import "features/auth/auth_api.dart";
import "features/companies/companies_api.dart";
import "features/companies/company_detail_screen.dart";
import "features/companies/companies_screen.dart";

void main() {
  runApp(const MobemboApp());
  
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState(){
    return HomePageState();
  }
}

class HomePageState extends State<HomePage> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("bienvenue sur mobembo"),elevation: 12,

      ),
      body: Center(
        child: Text("bienvenue sur mobembo mobile $_counter"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _counter++;
          });
        },
        child: const Icon(Icons.add),
      )
    );
  }
}

class MobemboApp extends StatelessWidget {
  const MobemboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mobembo",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFEA580C)),
        useMaterial3: true,
      ),
      home: const AppEntryScreen(),
    );
  }
}

class AppEntryScreen extends StatefulWidget {
  const AppEntryScreen({super.key});

  @override
  State<AppEntryScreen> createState() => _AppEntryScreenState();
}

class _AppEntryScreenState extends State<AppEntryScreen> {
  final ApiClient _apiClient = ApiClient();
  late final AuthApi _authApi = AuthApi(_apiClient);
  bool _showSplash = true;
  bool _authenticated = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.delayed(const Duration(milliseconds: 1400));
    final hasSession = await _authApi.hasSession();
    if (!mounted) return;
    setState(() {
      _showSplash = false;
      _authenticated = hasSession;
    });
  }

  void _onAuthenticated() {
    setState(() => _authenticated = true);
  }

  void _onLogout() {
    setState(() => _authenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) return const SplashScreen();
    if (!_authenticated) {
      return AuthChoiceScreen(
        authApi: _authApi,
        onAuthenticated: _onAuthenticated,
      );
    }
    return HomeScreen(
      apiClient: _apiClient,
      authApi: _authApi,
      onLogout: _onLogout,
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEA580C), Color(0xFFF97316), Color(0xFFF59E0B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Text(
            "MOBEMBO",
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({
    super.key,
    required this.authApi,
    required this.onAuthenticated,
  });

  final AuthApi authApi;
  final VoidCallback onAuthenticated;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEA580C), Color(0xFFF97316), Color(0xFFF59E0B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Text(
                "Voyagez avec Mobembo",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "Réservez votre billet de bus en quelques clics.",
                style: TextStyle(color: Color(0xFFFED7AA), fontSize: 15),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFEA580C),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(
                          authApi: authApi,
                          onAuthenticated: onAuthenticated,
                        ),
                      ),
                    );
                  },
                  child: const Text("Login"),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RegisterScreen(
                          authApi: authApi,
                          onAuthenticated: onAuthenticated,
                        ),
                      ),
                    );
                  },
                  child: const Text("S'inscrire"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authApi,
    required this.onAuthenticated,
  });

  final AuthApi authApi;
  final VoidCallback onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.authApi.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      widget.onAuthenticated();
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFEA580C),
                          child: Icon(
                            Icons.directions_bus,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "Connexion",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Connectez-vous a votre compte Mobembo",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.black54,
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          hintText: "votre@email.com",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Mot de passe",
                          hintText: "••••••••",
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text("Se connecter"),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text("Pas encore de compte ?"),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFEA580C),
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RegisterScreen(
                                    authApi: widget.authApi,
                                    onAuthenticated: widget.onAuthenticated,
                                  ),
                                ),
                              );
                            },
                            child: const Text("  S'inscrire"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.authApi,
    required this.onAuthenticated,
  });

  final AuthApi authApi;
  final VoidCallback onAuthenticated;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_passwordController.text != _confirmController.text) {
      setState(() => _error = "Les mots de passe ne correspondent pas");
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.authApi.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmController.text,
      );
      if (!mounted) return;
      widget.onAuthenticated();
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: Color(0xFFEA580C),
                          child: Icon(
                            Icons.directions_bus,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "Créer un compte",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Inscrivez-vous pour réserver vos billets Mobembo",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: "Nom complet",
                          hintText: "Votre nom",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          hintText: "votre@email.com",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: "Téléphone",
                          hintText: "+243 ... (optionnel)",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Mot de passe",
                          hintText: "••••••••",
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _confirmController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: "Confirmer le mot de passe",
                          hintText: "••••••••",
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text("S'inscrire"),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Déjà un compte ?"),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFEA580C),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(" Se connecter"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.apiClient,
    required this.authApi,
    required this.onLogout,
  });

  final ApiClient apiClient;
  final AuthApi authApi;
  final VoidCallback onLogout;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _currentUser;
  late final CompaniesApi _companiesApi = CompaniesApi(widget.apiClient);
  bool _companiesLoading = true;
  String? _companiesError;
  List<dynamic> _companies = const [];

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadCompanies();
  }

  Future<void> _loadCurrentUser() async {
    final user = await widget.authApi.getCurrentUser();
    if (!mounted) return;
    setState(() => _currentUser = user);
  }

  Future<void> _loadCompanies() async {
    setState(() {
      _companiesLoading = true;
      _companiesError = null;
    });
    try {
      final list = await _companiesApi.listCompanies();
      if (!mounted) return;
      setState(() => _companies = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _companiesError = e.message);
    } finally {
      if (!mounted) return;
      setState(() => _companiesLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final headline = Theme.of(context).textTheme.headlineMedium?.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.bold,
    );
    final userName = _currentUser?["name"]?.toString();
    final userEmail = _currentUser?["email"]?.toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mobembo"),
        actions: [
          if (_currentUser != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Tooltip(
                message: "${userName ?? "Utilisateur"}\n${userEmail ?? "-"}",
                child: CircleAvatar(
                  radius: 16,
                  child: Text(
                    (userName != null && userName.isNotEmpty)
                        ? userName[0].toUpperCase()
                        : "U",
                  ),
                ),
              ),
            ),
          IconButton(
            onPressed: () async {
              await widget.authApi.logout();
              widget.onLogout();
            },
            tooltip: "Déconnexion",
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFEA580C), Color(0xFFF97316), Color(0xFFF59E0B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Voyagez avec Mobembo", style: headline),
                const SizedBox(height: 10),
                const Text(
                  "Réservez votre billet de bus en quelques clics. Choisissez votre société de transport, votre destination et votre horaire.",
                  style: TextStyle(color: Color(0xFFFED7AA)),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFEA580C),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CompaniesScreen(apiClient: widget.apiClient),
                      ),
                    );
                  },
                  child: const Text("Réserver maintenant"),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              "Sociétés disponibles",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
          if (_companiesLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_companiesError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: ListTile(
                  title: const Text("Impossible de charger les sociétés"),
                  subtitle: Text(_companiesError!),
                  trailing: TextButton(
                    onPressed: _loadCompanies,
                    child: const Text("Réessayer"),
                  ),
                ),
              ),
            )
          else if (_companies.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: ListTile(
                  title: Text("Aucune société disponible"),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: _companies.map((item) {
                  final company = item as Map<String, dynamic>;
                  final count = company["_count"] as Map<String, dynamic>?;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEDD5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.directions_bus,
                          color: Color(0xFFEA580C),
                        ),
                      ),
                      title: Text(
                        company["name"]?.toString() ?? "-",
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        "${count?["routes"] ?? 0} destination(s) • ${count?["buses"] ?? 0} bus",
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CompanyDetailScreen(
                              apiClient: widget.apiClient,
                              company: company,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              "Comment ça marche",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: const [
                _StepTile(
                  step: 1,
                  title: "Choisir une société",
                  description: "Parcourez les sociétés de transport disponibles",
                  icon: Icons.directions_bus,
                ),
                _StepTile(
                  step: 2,
                  title: "Choisir la destination",
                  description: "Sélectionnez votre trajet parmi les destinations",
                  icon: Icons.place,
                ),
                _StepTile(
                  step: 3,
                  title: "Choisir l'horaire",
                  description: "Trouvez l'horaire qui vous convient le mieux",
                  icon: Icons.schedule,
                ),
                _StepTile(
                  step: 4,
                  title: "Payer et voyager",
                  description: "Payez via Mobile Money et recevez votre billet",
                  icon: Icons.credit_card,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
  });

  final int step;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFFFEDD5),
          child: Icon(icon, color: const Color(0xFFEA580C)),
        ),
        title: Text(
          "Étape $step - $title",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(description),
      ),
    );
  }
}
