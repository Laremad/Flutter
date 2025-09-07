import 'package:flutter/material.dart';
import '../models/citation.dart';
import '../services/api_service.dart';

class Home extends StatefulWidget {
  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Citation> citations = [];
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    print(' Application démarrée');
  }

  Future<void> _fetchNewQuote() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final citation = await ApiService.fetchRandomQuote();
      setState(() {
        citations.insert(0, citation);
        isLoading = false;
      });
      _showSnackBar('Citation ajoutée !', Colors.deepPurple.shade700);
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
      _showSnackBar('Erreur: ${e.toString()}', Colors.red);
    }
  }

  void _removeCitation(int index) {
    final citation = citations[index];
    setState(() {
      citations.removeAt(index);
    });

    _showSnackBarWithUndo(citation, index);
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showSnackBarWithUndo(Citation citation, int index) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Citation supprimée'),
        backgroundColor: Colors.deepPurple.shade700,
        action: SnackBarAction(
          label: 'Annuler',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              citations.insert(index, citation);
            });
          },
        ),
      ),
    );
  }

  void _clearAllCitations() {
    if (citations.isEmpty) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Confirmation'),
        content: Text('Supprimer toutes les citations ?'),
        actions: [
          TextButton(
            child: Text('Annuler'),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text('Confirmer', style: TextStyle(color: Colors.red)),
            onPressed: () {
              setState(() {
                citations.clear();
              });
              Navigator.pop(context);
              _showSnackBar('Toutes les citations ont été supprimées', Colors.deepPurple.shade700);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.format_quote, color: Colors.white),
            SizedBox(width: 8),
            Text('Citations Inspirantes'),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          if (citations.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear_all),
              onPressed: _clearAllCitations,
              tooltip: 'Supprimer tout',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.purple.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            _buildMainButton(),
            if (errorMessage != null) _buildErrorBox(),
            Expanded(
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 400),
                child: citations.isEmpty
                    ? _buildEmptyState()
                    : _buildCitationsList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : _fetchNewQuote,
        icon: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Icon(Icons.refresh),
        label: Text(isLoading ? 'Chargement...' : 'Récupérer une citation'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildErrorBox() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage!,
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.format_quote, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'Aucune citation pour le moment',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
          ),
          SizedBox(height: 8),
          Text(
            'Appuyez sur le bouton ci-dessus\npour récupérer votre première citation !',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildCitationsList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: citations.length,
      itemBuilder: (context, index) {
        final citation = citations[index];
        return Card(
          margin: EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"${citation.quote}"',
                  style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '— ${citation.author}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline),
                      color: Colors.grey[500],
                      onPressed: () => _removeCitation(index),
                      tooltip: 'Supprimer',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
 