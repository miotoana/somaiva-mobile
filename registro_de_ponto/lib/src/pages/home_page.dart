import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _mensagem = '';
  Position? _posicaoAtual;
  final double _latitudeTrabalho = -23.55052; // substitua pela latitude do ponto de trabalho
  final double _longitudeTrabalho = -46.633308; // substitua pela longitude do ponto de trabalho

  @override
  void initState() {
    super.initState();
    _obterPosicao();
  }

  Future<void> _obterPosicao() async {
    bool servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      setState(() => _mensagem = 'Serviço de localização desativado');
      return;
    }

    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        setState(() => _mensagem = 'Permissão de localização negada');
        return;
      }
    }

    Position posicao = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _posicaoAtual = posicao;
      _mensagem = 'Localização obtida';
    });
  }

  double _calcularDistancia(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  Future<void> _marcarPonto() async {
    if (_posicaoAtual == null) {
      setState(() => _mensagem = 'Não foi possível obter sua localização');
      return;
    }

    double distancia = _calcularDistancia(
      _latitudeTrabalho,
      _longitudeTrabalho,
      _posicaoAtual!.latitude,
      _posicaoAtual!.longitude,
    );

    if (distancia > 100) {
      setState(() => _mensagem = 'Você está fora do raio permitido de 100 metros');
      return;
    }

    User? usuario = _auth.currentUser;
    if (usuario == null) {
      setState(() => _mensagem = 'Usuário não autenticado');
      return;
    }

    await _firestore.collection('registros').add({
      'uid': usuario.uid,
      'email': usuario.email,
      'dataHora': Timestamp.now(),
      'latitude': _posicaoAtual!.latitude,
      'longitude': _posicaoAtual!.longitude,
    });

    setState(() => _mensagem = 'Ponto registrado com sucesso!');
  }

  @override
  Widget build(BuildContext context) {
    User? usuario = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcar Ponto'),
        backgroundColor: Colors.indigo,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Bem-vindo, ${usuario?.email ?? 'Usuário'}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _obterPosicao,
                child: const Text('Atualizar Localização'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _marcarPonto,
                child: const Text('Registrar Ponto'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _mensagem,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
