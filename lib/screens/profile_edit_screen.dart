import 'package:flutter/material.dart';

import '../models/models.dart';
import '../repos/qr_repository.dart';

/// QRコードのプロフィール編集画面。
/// 表示名・アイコン画像URL・自己紹介を編集し、ハブページ上部の表示をカスタマイズする。
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, required this.qr, required this.repo});

  final QrCodeInfo qr;
  final QrRepository repo;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late final _nameController =
      TextEditingController(text: widget.qr.profileName);
  late final _iconController =
      TextEditingController(text: widget.qr.profileIconUrl);
  late final _bioController = TextEditingController(text: widget.qr.profileBio);

  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _iconController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final iconUrl = _iconController.text.trim();
    final bio = _bioController.text.trim();

    if (iconUrl.isNotEmpty && !iconUrl.startsWith('https://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('アイコン画像URLはhttps://で始めてください')),
      );
      return;
    }
    if (name.isEmpty && bio.isEmpty && iconUrl.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('アイコンだけ設定する場合は表示名も入力してください')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.repo.updateProfile(
        qrId: widget.qr.id,
        profileName: name,
        profileIconUrl: iconUrl,
        profileBio: bio,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存に失敗しました: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('プロフィールを編集')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PreviewCard(
            nameController: _nameController,
            iconController: _iconController,
            bioController: _bioController,
            fallbackTitle: widget.qr.title,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '表示名（未入力ならQRコードの名前）',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _iconController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'アイコン画像URL（任意・https://）',
              helperText: '丸く切り抜いて表示されます。未設定なら表示名の頭文字を表示します。',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bioController,
            maxLines: 5,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: '自己紹介（任意）',
              helperText: 'ハブページの名前の下に表示されます。',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('保存'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// ハブページのヘッダーと同じ見た目のライブプレビュー。
/// TextFieldの入力に応じてリアルタイムに変わる。
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.nameController,
    required this.iconController,
    required this.bioController,
    required this.fallbackTitle,
  });

  final TextEditingController nameController;
  final TextEditingController iconController;
  final TextEditingController bioController;
  final String fallbackTitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF4F4F9),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('プレビュー（ハブページ上部）',
                style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: Listenable.merge([nameController, iconController]),
              builder: (context, _) {
                final name = nameController.text.trim();
                final displayName = name.isNotEmpty ? name : fallbackTitle;
                final iconUrl = iconController.text.trim();
                return Column(
                  children: [
                    _Avatar(iconUrl: iconUrl, name: displayName),
                    const SizedBox(height: 8),
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                );
              },
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: bioController,
              builder: (context, value, _) {
                final bio = value.text.trim();
                if (bio.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '（自己紹介を入力するとここに表示されます）',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Theme.of(context).disabledColor),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    bio,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

}

/// アイコンURLがあれば画像、なければ名前の頭文字を丸く表示するアバター。
class _Avatar extends StatelessWidget {
  const _Avatar({required this.iconUrl, required this.name});

  final String iconUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    if (iconUrl.startsWith('https://')) {
      return CircleAvatar(
        radius: 36,
        foregroundImage: NetworkImage(iconUrl),
        onForegroundImageError: (_, _) {},
        child: Text(name.isNotEmpty ? name.characters.first : '?'),
      );
    }
    return CircleAvatar(
      radius: 36,
      backgroundColor: const Color(0xFF3F51B5),
      foregroundColor: Colors.white,
      child: Text(
        name.isNotEmpty ? name.characters.first : '?',
        style: const TextStyle(fontSize: 28),
      ),
    );
  }
}
