import 'package:flutter/material.dart';
import '../services/channel_service.dart';

class ChatDashboardScreen extends StatefulWidget {
  const ChatDashboardScreen({super.key});

  @override
  State<ChatDashboardScreen> createState() => _ChatDashboardScreenState();
}

class _ChatDashboardScreenState extends State<ChatDashboardScreen> {
  final ChannelService _channelService = ChannelService();
  final _searchController = TextEditingController();
  late Future<List<dynamic>> _channelsFuture;
  List<dynamic> _allChannels = [];
  List<dynamic> _filteredChannels = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadChannels();
    _searchController.addListener(_handleSearch);
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearch);
    _searchController.dispose();
    super.dispose();
  }

  void _loadChannels() {
    setState(() {
      _channelsFuture = _channelService.fetchChannels().then((data) {
        _allChannels = data;
        _filteredChannels = data;
        return data;
      });
    });
  }

  void _handleSearch() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredChannels = _allChannels;
        _isSearching = false;
      } else {
        _isSearching = true;
        _filteredChannels = _allChannels.where((channel) {
          final name = (channel['name'] ?? '').toString().toLowerCase();
          final desc = (channel['description'] ?? '').toString().toLowerCase();
          return name.contains(query) || desc.contains(query);
        }).toList();
      }
    });
  }

  // FIXED LIFE CYCLE IMPLEMENTATION LAYER
  void _showCreateChannelModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161820),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // Instantiate controllers local to the builder frame context
        final nameModalController = TextEditingController();
        final descModalController = TextEditingController();
        final formKey = GlobalKey<FormState>();
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Initialize Core Node',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white38),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    
                    const Text('CHANNEL ADDRESS ID', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueAccent, letterSpacing: 1.2)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: nameModalController,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'System pipeline mapping identifier required' : null,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF0D0E12),
                        hintText: 'e.g. engineering-ops',
                        hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
                        prefixIcon: const Icon(Icons.tag_rounded, size: 18, color: Colors.white30),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF232634))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text('SCOPE DESCRIPTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blueAccent, letterSpacing: 1.2)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: descModalController,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFF0D0E12),
                        hintText: 'Enter context parameters for this data vector...',
                        hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF232634))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
                      ),
                    ),
                    const SizedBox(height: 32),

                    isSaving
                        ? const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator(color: Colors.blueAccent)))
                        : SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () async {
                                if (!formKey.currentState!.validate()) return;

                                setModalState(() => isSaving = true);
                                final result = await _channelService.createChannel(
                                  nameModalController.text.trim(),
                                  descModalController.text.trim(),
                                );
                                
                                if (!context.mounted) return;
                                setModalState(() => isSaving = false);

                                if (result['success'] == true) {
                                  // REMOVED MANUALLY CONTROLLED CONTROLLER DISPOSAL CODES FROM HERE!
                                  Navigator.pop(context); // Dismiss sheet context safely
                                  _loadChannels(); // Re-index state pipeline data models
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(backgroundColor: Colors.redAccent, content: Text(result['error'] ?? 'Transaction failure.')),
                                  );
                                }
                              },
                              child: const Text('Deploy Workspace Node', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                            ),
                          ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161820),
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('GoCHaT Core', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, letterSpacing: -0.5)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.blueAccent),
            onPressed: _loadChannels,
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User Session profile hub context active.')),
                );
              },
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.blueAccent,
                child: Icon(Icons.person_rounded, size: 18, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateChannelModal,
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
        label: const Text('New Channel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.2)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF161820),
                hintText: 'Search workspace channels, keys, or targets...',
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Colors.blueAccent),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16, color: Colors.white38),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF232634), width: 1.2)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Colors.blueAccent, width: 1.5)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 12.0),
            child: Text(
              _isSearching ? 'FILTERED QUERY RESULT' : 'LIVE SERVER CHANNELS', 
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueAccent, letterSpacing: 1.2),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _channelsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Pipeline Error: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)),
                  );
                }

                final displayList = _isSearching ? _filteredChannels : (snapshot.data ?? []);
                
                if (displayList.isEmpty) {
                  return Center(
                    child: Text(
                      _isSearching ? 'No nodes match search query criteria.' : 'No active database channels found.', 
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: displayList.length,
                  padding: const EdgeInsets.only(bottom: 80), 
                  separatorBuilder: (context, index) => const Divider(color: Color(0xFF161820), height: 1),
                  itemBuilder: (context, index) {
                    final channel = displayList[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161820),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.tag_rounded, color: Colors.blueAccent, size: 20),
                      ),
                      title: Text(
                        channel['name'] ?? 'Unnamed Channel',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 15),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          channel['description'] ?? 'No channel payload description set.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF747A94), fontSize: 13),
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white24, size: 20),
                      onTap: () {},
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}