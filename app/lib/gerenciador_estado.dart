import 'package:flutter/material.dart';
import 'package:scametal/api/servicos.dart';

enum EmExibicao { telaMetais, telaDetalhes, telaSugestoes }

class GerenciadorEstado extends ChangeNotifier {
  static const int _tamanhoPagina = 4;

  final _servicoMetais = ServicoMetais();

  EmExibicao _exibicao = EmExibicao.telaMetais;
  EmExibicao get exibicao => _exibicao;

  int id = -1;
  int get idMetal => id;

  List<Map<String, dynamic>> _metais = [];
  List<Map<String, dynamic>> get metais => _metais;

  int _ultimoId = 0;
  String? _buscaAtual;
  bool _temMais = true;

  bool get temMais => _temMais;

  bool carregando = true;
  bool carregandoMais = false;
  String? erro;
  String? erroMais;

  Future<void> carregarMetais({String? busca}) async {
    _metais = [];
    _ultimoId = 0;
    _buscaAtual = busca?.trim();
    if (_buscaAtual?.isEmpty ?? false) _buscaAtual = null;

    _temMais = true;
    carregando = true;
    carregandoMais = false;
    erro = null;
    erroMais = null;
    notifyListeners();

    try {
      final resposta = await _servicoMetais.getMetaisApos(
        _ultimoId,
        _tamanhoPagina,
        busca: _buscaAtual,
      );

      final dados = resposta['metais'];
      if (dados is! List) {
        throw const FormatException('Resposta inválida da API de metais.');
      }

      final novosMetais = List<Map<String, dynamic>>.from(dados);
      _metais = novosMetais;
      _atualizarCursor(novosMetais);
    } catch (e) {
      erro = 'Não foi possível carregar os metais: $e';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  Future<void> carregarMaisMetais() async {
    if (carregando || carregandoMais || !_temMais) return;

    carregandoMais = true;
    erroMais = null;
    notifyListeners();

    try {
      final resposta = await _servicoMetais.getMetaisApos(
        _ultimoId,
        _tamanhoPagina,
        busca: _buscaAtual,
      );

      final dados = resposta['metais'];
      if (dados is! List) {
        throw const FormatException('Resposta inválida da API de metais.');
      }

      final novosMetais = List<Map<String, dynamic>>.from(dados);
      _metais.addAll(novosMetais);
      _atualizarCursor(novosMetais);
    } catch (e) {
      erroMais = 'Não foi possível carregar mais metais: $e';
    } finally {
      carregandoMais = false;
      notifyListeners();
    }
  }

  void _atualizarCursor(List<Map<String, dynamic>> novosMetais) {
    if (novosMetais.isNotEmpty) {
      _ultimoId = novosMetais.last['id'] as int;
    }

    _temMais = novosMetais.length == _tamanhoPagina;
  }

  void exibirMetais() {
    _exibicao = EmExibicao.telaMetais;
    notifyListeners();
  }

  void exibirDetalhes(int id) {
    _exibicao = EmExibicao.telaDetalhes;
    this.id = id;
    notifyListeners();
  }

  void exibirSugestoes() {
    _exibicao = EmExibicao.telaSugestoes;
    notifyListeners();
  }
}

late GerenciadorEstado estadoApp;