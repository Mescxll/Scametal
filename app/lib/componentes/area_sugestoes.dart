import 'package:flutter/material.dart';
import 'package:scametal/api/servicos.dart';
import 'package:scametal/autenticador.dart';
import 'package:scametal/usuario.dart';

class TelaSugestoes extends StatefulWidget {
  final dynamic title;

  const TelaSugestoes({super.key, required this.title});

  @override
  State<TelaSugestoes> createState() => _TelaSugestoesState();
}

class _TelaSugestoesState extends State<TelaSugestoes> {
  final _servicoMetais = ServicoMetais();
  final _servicoSugestoes = ServicoSugestoes();
  final _sugestoes = <Map<String, dynamic>>[];

  List<String> _metais = [];
  Usuario? _usuario;
  String? _metal1;
  String? _metal2;
  double _percentual1 = 5;
  bool _carregando = true;
  bool _carregandoMetais = true;
  bool _enviando = false;
  String? _erro;
  String? _erroMetais;

  @override
  void initState() {
    super.initState();
    _carregarUsuario();
    _carregarMetais();
    _carregarSugestoes();
  }

  Future<void> _carregarUsuario() async {
    final usuario = await Autenticador.recuperarUsuario();
    if (mounted) setState(() => _usuario = usuario);
  }

  Future<void> _carregarMetais() async {
    try {
      final resposta = await _servicoMetais.getMetais(1, 100);
      final registros =
          List<Map<String, dynamic>>.from(resposta['metais'] as List);
      final nomes = registros
          .map((registro) =>
              (registro['metal'] as Map<String, dynamic>)['nome'] as String)
          .toList();

      if (!mounted) return;

      setState(() {
        _metais = nomes;
        if (_metais.isNotEmpty) {
          _metal1 = _metais.contains('Atium') ? 'Atium' : _metais.first;
        }
        if (_metais.length > 1) {
          _metal2 = _metais.contains('Estanho') && _metal1 != 'Estanho'
              ? 'Estanho'
              : _metais.firstWhere((metal) => metal != _metal1);
        }
        _carregandoMetais = false;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _erroMetais = 'Não foi possível carregar os metais: $erro';
        _carregandoMetais = false;
      });
    }
  }

  Future<void> _carregarSugestoes() async {
    if (!_carregando && mounted) {
      setState(() {
        _carregando = true;
        _erro = null;
      });
    }

    try {
      final resposta = await _servicoSugestoes.getSugestoes(1, 100);
      final dados =
          List<Map<String, dynamic>>.from(resposta['sugestoes'] as List);

      if (!mounted) return;

      setState(() {
        _sugestoes
          ..clear()
          ..addAll(dados);
        _carregando = false;
        _erro = null;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _erro = 'Não foi possível carregar as sugestões: $erro';
        _carregando = false;
      });
    }
  }

  Future<void> _enviarSugestao() async {
    if (_usuario == null ||
        _metal1 == null ||
        _metal2 == null ||
        _enviando) {
      return;
    }

    if (_metal1 == _metal2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escolha dois metais diferentes.')),
      );
      return;
    }

    final percentual1 = _percentual1.round();

    setState(() => _enviando = true);

    try {
      final resultado = await _servicoSugestoes.adicionar(
        metal1: _metal1!,
        percentual1: percentual1,
        metal2: _metal2!,
        percentual2: 100 - percentual1,
        usuario: _usuario!,
      );

      if (!mounted) return;

      if (resultado != Resultado.sucesso) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível enviar a sugestão.')),
        );
        return;
      }

      await _carregarSugestoes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sugestão enviada com sucesso.')),
      );
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar sugestão: $erro')),
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 223, 64, 16),
      appBar: AppBar(
        title: Text(widget.title.toString()),
        backgroundColor: Colors.white,
        foregroundColor: const Color.fromARGB(255, 223, 64, 16),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Sugestões da comunidade',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (_carregando)
            const Center(child: CircularProgressIndicator())
          else if (_erro != null)
            Text(_erro!, style: const TextStyle(color: Colors.white))
          else if (_sugestoes.isEmpty)
            const Text(
              'Ainda não há sugestões.',
              style: TextStyle(color: Colors.white),
            )
          else
            ..._sugestoes.map(
              (sugestao) => Card(
                child: ListTile(
                  title: Text(
                    '${sugestao['percentual1']}% ${sugestao['metal1']} + '
                    '${sugestao['percentual2']}% ${sugestao['metal2']}',
                  ),
                  subtitle: Text('Sugerida por ${sugestao['usuario']}'),
                  subtitleTextStyle: const TextStyle(
                    color: Color.fromARGB(255, 223, 64, 16),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (_usuario == null)
            const Card(
              color: Colors.white60,
              child: ListTile(
                title: Text(
                  'Faça login para enviar uma sugestão',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            _formulario(),
        ],
      ),
    );
  }

  Widget _formulario() {
    if (_carregandoMetais) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erroMetais != null) {
      return Text(_erroMetais!, style: const TextStyle(color: Colors.white));
    }

    if (_metais.length < 2 || _metal1 == null || _metal2 == null) {
      return const Text(
        'Não há metais suficientes para criar uma sugestão.',
        style: TextStyle(color: Colors.white),
      );
    }

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text(
              'Sua sugestão de liga',
              style: TextStyle(
                color: Color.fromARGB(255, 223, 64, 16),
                fontWeight: FontWeight.bold,
              ),
            ),
            _campoMetal(_metal1!, (metal) {
              if (metal != null) setState(() => _metal1 = metal);
            }),
            _campoMetal(_metal2!, (metal) {
              if (metal != null) setState(() => _metal2 = metal);
            }),
            Text(
              '${_percentual1.round()}% $_metal1 + '
              '${100 - _percentual1.round()}% $_metal2',
            ),
            Slider(
              value: _percentual1,
              min: 1,
              max: 99,
              divisions: 98,
              activeColor: const Color.fromARGB(255, 223, 64, 16),
              onChanged: (valor) => setState(() => _percentual1 = valor),
            ),
            ElevatedButton(
              onPressed: _enviando ? null : _enviarSugestao,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 223, 64, 16),
                foregroundColor: Colors.white,
              ),
              child: Text(_enviando ? 'Enviando...' : 'Enviar sugestão'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campoMetal(
    String selecionado,
    ValueChanged<String?> aoMudar,
  ) {
    return DropdownButtonFormField<String>(
      value: selecionado,
      items: _metais
          .map((metal) => DropdownMenuItem(value: metal, child: Text(metal)))
          .toList(),
      onChanged: aoMudar,
    );
  }
}