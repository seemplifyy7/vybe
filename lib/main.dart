import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const vybeBg = Color(0xFF0B0912);
const vybeSurface = Color(0xFF191424);
const vybePurple = Color(0xFF9B6DFF);
const vybeMuted = Color(0xFFAAA3B8);
const vybeUrl = String.fromEnvironment('SUPABASE_URL');
const vybeKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
bool get supabaseConfigured => vybeUrl.isNotEmpty && vybeKey.isNotEmpty;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseConfigured) {
    await Supabase.initialize(url: vybeUrl, publishableKey: vybeKey);
  }
  runApp(const VybeApp());
}

class VybeApp extends StatelessWidget {
  const VybeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'VYBE',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: vybeBg,
      colorScheme: ColorScheme.fromSeed(seedColor: vybePurple, brightness: Brightness.dark, surface: vybeSurface),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: vybeSurface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: vybePurple)),
      ),
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    if (!supabaseConfigured) return const WelcomeScreen();
    final client = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? client.auth.currentSession;
        return session == null ? const WelcomeScreen() : const VybeNavigation();
      },
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Spacer(),
          const BrandMark(size: 34),
          const SizedBox(height: 25),
          const Text('MOVE. EARN.\nLEVEL UP.', style: TextStyle(fontSize: 43, height: 1.08, fontWeight: FontWeight.w900, letterSpacing: -1.2)),
          const SizedBox(height: 18),
          const Text('Turn every step into progress. Walk, run, complete challenges and rise through the ranks.', style: TextStyle(color: vybeMuted, fontSize: 15, height: 1.6)),
          const SizedBox(height: 30),
          const FeatureLine(icon: Icons.directions_walk, text: 'Track your movement'),
          const FeatureLine(icon: Icons.bolt, text: 'Earn XP and VYBE rewards'),
          const FeatureLine(icon: Icons.emoji_events_outlined, text: 'Compete with the world'),
          const Spacer(),
          PrimaryButton(label: 'Create account', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen(signUp: true)))),
          const SizedBox(height: 12),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), foregroundColor: Colors.white, side: const BorderSide(color: Colors.white24), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen(signUp: false))),
            child: const Text('I already have an account'),
          ),
          if (!supabaseConfigured) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VybeNavigation())),
              child: const Text('Preview the app (demo mode)', style: TextStyle(color: vybePurple)),
            ),
            const Text('Connect Supabase to enable real accounts and saved sessions.', textAlign: TextAlign.center, style: TextStyle(color: vybeMuted, fontSize: 11)),
          ],
          const SizedBox(height: 12),
        ]),
      ),
    ),
  );
}

class AuthScreen extends StatefulWidget {
  final bool signUp;
  const AuthScreen({super.key, required this.signUp});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  bool obscure = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    if (!supabaseConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add your Supabase keys to enable authentication.')));
      return;
    }
    setState(() => loading = true);
    try {
      final auth = Supabase.instance.client.auth;
      if (widget.signUp) {
        final response = await auth.signUp(
          email: emailController.text.trim(),
          password: passwordController.text,
          data: {'full_name': nameController.text.trim()},
        );
        if (!mounted) return;
        if (response.session == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created. Check your email to verify it, then log in.')));
        }
      } else {
        await auth.signInWithPassword(email: emailController.text.trim(), password: passwordController.text);
      }
    } on AuthException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Something went wrong: $error')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: vybeBg, title: const BrandMark(size: 22)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(widget.signUp ? 'Create your account' : 'Welcome back', style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(widget.signUp ? 'Start your VYBE journey today.' : 'Log in and keep your momentum.', style: const TextStyle(color: vybeMuted)),
              const SizedBox(height: 28),
              if (widget.signUp) ...[
                TextFormField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)), validator: (v) => v == null || v.trim().isEmpty ? 'Enter your name' : null),
                const SizedBox(height: 15),
              ],
              TextFormField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined)), validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
              const SizedBox(height: 15),
              TextFormField(
                controller: passwordController,
                obscureText: obscure,
                decoration: InputDecoration(labelText: 'Password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                validator: (v) => v == null || v.length < 6 ? 'Use at least 6 characters' : null,
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: widget.signUp ? 'Create account' : 'Log in', loading: loading, onPressed: submit),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AuthScreen(signUp: !widget.signUp))),
                child: Text(widget.signUp ? 'Already registered? Log in' : 'New to VYBE? Create an account'),
              ),
            ]),
          ),
        ),
      ),
    ),
  );
}

class VybeNavigation extends StatefulWidget {
  const VybeNavigation({super.key});
  @override
  State<VybeNavigation> createState() => _VybeNavigationState();
}

class _VybeNavigationState extends State<VybeNavigation> {
  int selectedIndex = 0;
  final screens = const [HomeScreen(), ActivityScreen(), ChallengesScreen(), LeaderboardScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: selectedIndex, children: screens),
    bottomNavigationBar: NavigationBar(
      backgroundColor: vybeSurface,
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => setState(() => selectedIndex = index),
      indicatorColor: vybePurple.withValues(alpha: .18),
      height: 68,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.directions_walk_outlined), selectedIcon: Icon(Icons.directions_walk_rounded), label: 'Activity'),
        NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag_rounded), label: 'Challenges'),
        NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events_rounded), label: 'Ranks'),
        NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
      ],
    ),
  );
}

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, required this.size});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.bolt_rounded, color: vybePurple, size: size + 5),
    const SizedBox(width: 7),
    Text('VYBE', style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, letterSpacing: 2)),
  ]);
}

class PageHeader extends StatelessWidget {
  final String title, subtitle;
  const PageHeader({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const BrandMark(size: 22),
    const SizedBox(height: 28),
    Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6),
    Text(subtitle, style: const TextStyle(color: vybeMuted, fontSize: 13)),
  ]);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PageHeader(title: 'Good evening 👋', subtitle: 'Every step counts. Make today yours.'),
        const SizedBox(height: 25),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF432765), vybeSurface]), borderRadius: BorderRadius.circular(20)),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('YOUR CURRENT LEVEL', style: TextStyle(color: vybeMuted, fontSize: 11, letterSpacing: 1.5)),
            SizedBox(height: 9),
            Text('LEVEL 01', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
            SizedBox(height: 17),
            LinearProgressIndicator(value: .25, minHeight: 7, backgroundColor: Colors.white12, valueColor: AlwaysStoppedAnimation(vybePurple)),
            SizedBox(height: 9),
            Text('250 / 1,000 XP to Level 2', style: TextStyle(color: vybeMuted, fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 25),
        const SectionLabel('TODAY’S ACTIVITY'),
        const SizedBox(height: 13),
        const Row(children: [
          Expanded(child: StatCard(title: 'Steps', value: '0', unit: 'Goal: 10,000', icon: Icons.directions_walk)),
          SizedBox(width: 12),
          Expanded(child: StatCard(title: 'Distance', value: '0.0', unit: 'Kilometres', icon: Icons.route)),
        ]),
        const SizedBox(height: 12),
        const Row(children: [
          Expanded(child: StatCard(title: 'Tokens', value: '0', unit: 'VYBE balance', icon: Icons.monetization_on_outlined)),
          SizedBox(width: 12),
          Expanded(child: StatCard(title: 'Streak', value: '0', unit: 'Days in a row', icon: Icons.local_fire_department)),
        ]),
        const SizedBox(height: 25),
        const SectionLabel('DAILY OBJECTIVE'),
        const SizedBox(height: 12),
        const InfoTile(icon: Icons.flag_rounded, title: 'Take your first 10,000 steps', subtitle: 'Reward: 30 VYBE Tokens'),
      ]),
    ),
  );
}

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  bool walking = true;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PageHeader(title: 'Your Activity', subtitle: 'Track every move and every kilometre.'),
        const SizedBox(height: 24),
        const StatCard(title: 'Total steps today', value: '0', unit: 'Steps', icon: Icons.directions_walk),
        const SizedBox(height: 18),
        Container(
          height: 190,
          width: double.infinity,
          decoration: BoxDecoration(color: vybeSurface, borderRadius: BorderRadius.circular(18), border: Border.all(color: Colors.white10)),
          child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.map_outlined, color: vybePurple, size: 48),
            SizedBox(height: 12),
            Text('Your GPS map will appear here'),
            SizedBox(height: 6),
            Text('Route tracking is coming next', style: TextStyle(color: vybeMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 22),
        const SectionLabel('ACTIVITY MODE'),
        const SizedBox(height: 12),
        Row(children: [
          ModeButton(icon: Icons.directions_walk, label: 'Walking', active: walking, onTap: () => setState(() => walking = true)),
          const SizedBox(width: 12),
          ModeButton(icon: Icons.directions_run, label: 'Running', active: !walking, onTap: () => setState(() => walking = false)),
        ]),
        const SizedBox(height: 20),
        PrimaryButton(label: 'Start activity', onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('GPS activity tracking will be added in the next development stage.')))),
      ]),
    ),
  );
}

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        PageHeader(title: 'Challenges', subtitle: 'Push yourself. Earn rewards.'),
        SizedBox(height: 25),
        ChallengeCard(title: 'Daily Steps', description: 'Reach 10,000 steps today.', reward: '30 Tokens', icon: Icons.directions_walk),
        SizedBox(height: 13),
        ChallengeCard(title: 'Running Rookie', description: 'Complete your first 2 km run.', reward: '25 Tokens', icon: Icons.directions_run),
        SizedBox(height: 13),
        ChallengeCard(title: 'Consistency', description: 'Stay active for 7 consecutive days.', reward: '50 Tokens', icon: Icons.local_fire_department),
      ]),
    ),
  );
}

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String selected = 'Global';
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const PageHeader(title: 'Leaderboard', subtitle: 'See how you rank against the world.'),
        const SizedBox(height: 23),
        Row(children: ['Global', 'Country', 'Friends'].map((name) => Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 7),
            child: ChoiceChip(
              label: SizedBox(width: double.infinity, child: Text(name, textAlign: TextAlign.center)),
              selected: selected == name,
              onSelected: (_) => setState(() => selected = name),
              selectedColor: vybePurple,
              backgroundColor: vybeSurface,
              showCheckmark: false,
              side: BorderSide.none,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        )).toList()),
        const SizedBox(height: 35),
        const Center(child: Column(children: [
          Icon(Icons.emoji_events_rounded, color: vybePurple, size: 58),
          SizedBox(height: 10),
          Text('TOP 100', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          Text('Compete. Progress. Rise.', style: TextStyle(color: vybeMuted)),
        ])),
        const SizedBox(height: 27),
        InfoTile(icon: Icons.leaderboard_rounded, title: '$selected rankings coming soon', subtitle: 'Your weekly XP ranking will appear here.'),
      ]),
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: vybeSurface,
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to log out of VYBE?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    if (supabaseConfigured) {
      await Supabase.instance.client.auth.signOut();
    } else {
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabaseConfigured ? Supabase.instance.client.auth.currentUser : null;
    final fullName = user?.userMetadata?['full_name'] as String?;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const PageHeader(title: 'My Profile', subtitle: 'Your journey. Your achievements.'),
          const SizedBox(height: 30),
          Center(child: Column(children: [
            const CircleAvatar(radius: 43, backgroundColor: vybeSurface, child: Icon(Icons.person, color: vybePurple, size: 45)),
            const SizedBox(height: 12),
            Text(fullName?.isNotEmpty == true ? fullName! : 'VYBE Member', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(user?.email ?? 'Level 01 • Newcomer', style: const TextStyle(color: vybeMuted)),
          ])),
          const SizedBox(height: 30),
          const InfoTile(icon: Icons.emoji_events_outlined, title: 'My Achievements', subtitle: 'Your badges and milestones'),
          const SizedBox(height: 10),
          const InfoTile(icon: Icons.account_balance_wallet_outlined, title: 'Token Wallet', subtitle: 'Your VYBE token balance'),
          const SizedBox(height: 10),
          const InfoTile(icon: Icons.settings_outlined, title: 'Settings', subtitle: 'Account and app preferences'),
          const SizedBox(height: 10),
          const InfoTile(icon: Icons.help_outline, title: 'Help and Support', subtitle: 'Get help with VYBE'),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: Colors.redAccent, side: BorderSide(color: Colors.redAccent.withValues(alpha: .35)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              onPressed: () => logout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
            ),
          ),
        ]),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1, fontSize: 13));
}

class StatCard extends StatelessWidget {
  final String title, value, unit;
  final IconData icon;
  const StatCard({super.key, required this.title, required this.value, required this.unit, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: vybeSurface, borderRadius: BorderRadius.circular(17), border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: vybePurple, size: 23),
      const SizedBox(height: 15),
      Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      Text(title, style: const TextStyle(color: vybeMuted, fontSize: 12)),
      const SizedBox(height: 4),
      Text(unit, style: const TextStyle(color: vybePurple, fontSize: 11)),
    ]),
  );
}

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const InfoTile({super.key, required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: vybeSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
    child: Row(children: [
      Icon(icon, color: vybePurple, size: 27),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: vybeMuted, fontSize: 12)),
      ])),
      const Icon(Icons.chevron_right, color: vybeMuted),
    ]),
  );
}

class ChallengeCard extends StatelessWidget {
  final String title, description, reward;
  final IconData icon;
  const ChallengeCard({super.key, required this.title, required this.description, required this.reward, required this.icon});
  @override
  Widget build(BuildContext context) => InfoTile(icon: icon, title: title, subtitle: '$description • Reward: $reward');
}

class ModeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const ModeButton({super.key, required this.icon, required this.label, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: active ? vybePurple.withValues(alpha: .17) : vybeSurface, borderRadius: BorderRadius.circular(15), border: Border.all(color: active ? vybePurple : Colors.white10)),
        child: Column(children: [
          Icon(icon, color: vybePurple, size: 29),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ),
    ),
  );
}

class FeatureLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const FeatureLine({super.key, required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Row(children: [
      Icon(icon, color: vybePurple, size: 21),
      const SizedBox(width: 12),
      Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
    ]),
  );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool loading;
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.loading = false});
  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(backgroundColor: vybePurple, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
    onPressed: loading ? null : onPressed,
    child: loading ? const SizedBox(height: 21, width: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(label),
  );
}
