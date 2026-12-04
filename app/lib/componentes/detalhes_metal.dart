import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scametal/autenticador.dart';
import 'package:scametal/usuario.dart';
import 'package:scametal/componentes/cartao_comentario.dart';
import 'package:scametal/api/servicos.dart';

class TelaDetalhesMetal extends StatefulWidget {
  final dynamic metal;
  
  const TelaDetalhesMetal({super.key, required this.metal});

  @override
  State<TelaDetalhesMetal> createState() => _TelaDetalhesMetalState();
}

class _TelaDetalhesMetalState extends State<TelaDetalhesMetal> {
  final TextEditingController _comentarioController = TextEditingController();
  final _servicoComentarios = ServicoComentarios();
  Usuario? _usuarioLogado;
  List<Map<String, dynamic>> _comentarios = [];
  bool _carregandoComentarios = true;
  String? _erroComentarios;

  final _servicoCurtidas = ServicoCurtidas();
  late int _curtidas;
  bool _curtido = false;
  bool _carregandoCurtida = true;
  bool _atualizandoCurtida = false;

  @override
  void initState() {
    super.initState();
    _curtidas = widget.metal['curtidas'] as int;
    _carregarComentarios();
    _carregarUsuarioLogado();
  }

  Future<void> _carregarUsuarioLogado() async {
    final usuario = await Autenticador.recuperarUsuario();

    if (!mounted) return;

    setState(() => _usuarioLogado = usuario);

    if (usuario == null) {
      setState(() => _carregandoCurtida = false);
      return;
    }

    try {
      final curtido = await _servicoCurtidas.curtiu(
        usuario,
        widget.metal['id'] as int,
      );

      if (!mounted) return;
      setState(() => _curtido = curtido);
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível consultar a curtida: $erro')),
      );
    } finally {
      if (mounted) setState(() => _carregandoCurtida = false);
    }
  }

  Future<void> _alternarCurtida() async {
    final usuario = _usuarioLogado;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para curtir.')),
      );
      return;
    }

    if (_atualizandoCurtida) return;

    setState(() => _atualizandoCurtida = true);

    try {
      final resposta = _curtido
          ? await _servicoCurtidas.descurtir(
              usuario,
              widget.metal['id'] as int,
            )
          : await _servicoCurtidas.curtir(
              usuario,
              widget.metal['id'] as int,
            );

      if (!mounted) return;

      setState(() {
        _curtido = resposta['curtiu'] as bool;
        _curtidas = resposta['curtidas'] as int;
      });
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível atualizar a curtida: $erro')),
      );
    } finally {
      if (mounted) setState(() => _atualizandoCurtida = false);
    }
  }

  @override
  void dispose() {
    _comentarioController.dispose();
    super.dispose();
  }

  Future<void> _carregarComentarios() async {
    try {
      final resposta = await _servicoComentarios.getComentarios(
        widget.metal['id'] as int,
        null,
        100,
      );
      final comentarios =
          List<Map<String, dynamic>>.from(resposta['comentarios'] as List);

      if (!mounted) return;

      setState(() {
        _comentarios = comentarios;
        _carregandoComentarios = false;
        _erroComentarios = null;
      });
    } catch (erro) {
      if (!mounted) return;

      setState(() {
        _erroComentarios = 'Não foi possível carregar os comentários: $erro';
        _carregandoComentarios = false;
      });
    }
  }

  Future<void> _inserirComentario() async {
    final conteudo = _comentarioController.text.trim();

    if (conteudo.isEmpty) return;

    final Usuario? usuario = await Autenticador.recuperarUsuario();

    if (!mounted) return;

    if (usuario == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Faça login para comentar.')),
      );
      return;
    }

    try {
      final resultado = await _servicoComentarios.adicionar(
        widget.metal['id'] as int,
        usuario,
        conteudo,
      );

      if (!mounted) return;

      if (resultado != Resultado.sucesso) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível enviar o comentário.')),
        );
        return;
      }

      _comentarioController.clear();
      await _carregarComentarios();
    } catch (erro) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao enviar comentário: $erro')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final arquivoImagem = widget.metal['metal']['imagem']['arquivo'] as String;
    final arquivoIcon = arquivoImagem.replaceFirst('.jpeg', '_icon.svg');

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 223, 64, 16),
      appBar: AppBar(
        title: Text(widget.metal['metal']['nome'].toString()),
        foregroundColor: const Color.fromARGB(255, 223, 64, 16),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 28,
          color: const Color.fromARGB(255, 223, 64, 16),
        ),
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SizedBox(height: 18),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                formatarURLArquivo(arquivoImagem),
                height: 250,
                fit: BoxFit.cover,
                errorBuilder: (context, erro, stackTrace) =>
                    const Icon(Icons.broken_image, color: Colors.white, size: 48),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              SvgPicture.network(
                formatarURLArquivo(arquivoIcon),
                width: 45,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.metal['metal']['nome'].toString(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                ),
              ),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: _curtido ? 'Descurtir' : 'Curtir',
                    onPressed: _carregandoCurtida || _atualizandoCurtida
                        ? null
                        : _alternarCurtida,
                    icon: Icon(
                      _curtido ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _curtidas.toString(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          _itemDetalhe('Categoria', widget.metal['metal']['categoria'].toString()),
          _itemDetalhe(
            'Nomeclatura alomântica',
            widget.metal['metal']['tipoAlomantico'].toString(),
          ),
          _itemDetalhe(
            'Poder alomântico',
            widget.metal['metal']['poderAlomantico'].toString(),
          ),
          _itemDetalhe(
            'Poder feruquêmico',
            widget.metal['metal']['poderFeruquemico'].toString(),
          ),
          if (widget.metal['metal']['possuiLiga'] == true &&
              widget.metal['metal']['liga'] is List)
            _itemDetalhe(
              'Liga',
              (widget.metal['metal']['liga'] as List).join(', '),
            ),
          const SizedBox(height: 55),
          const Text(
            'Comentários',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _comentarioController,
            maxLines: 1,
            style: const TextStyle(
              color: Color.fromARGB(255, 223, 64, 16),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hint: Row(
                children: const [
                  Icon(
                    Icons.comment_outlined,
                    color: Color.fromARGB(255, 223, 64, 16),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Escreva um comentário',
                    style: TextStyle(
                      color: Color.fromARGB(255, 223, 64, 16),
                    ),
                  ),
                ],
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8), 
          ElevatedButton(
            onPressed: _carregandoComentarios ? null : _inserirComentario,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color.fromARGB(255, 223, 64, 16),
              elevation: 0,
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Enviar comentário'),
          ), 
          const SizedBox(height: 25),
                    if (_erroComentarios != null)
            Text(
              _erroComentarios!,
              style: const TextStyle(color: Colors.white),
            ),
          if (_carregandoComentarios)
            const Center(child: CircularProgressIndicator())
          else
            ..._comentarios.map(
            (comentario) => CartaoComentario(
              comentario: comentario,
              comentarioDoUsuario:
                  comentario['user']['email'] == _usuarioLogado?.email,
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemDetalhe(String titulo, String valor) {
    return Card(
      color: Colors.white,
      child: ListTile(
        title: Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color.fromARGB(255, 223, 64, 16),
          ),
        ),
        subtitle: Text(
          valor,
          style: const TextStyle(
            color: Color.fromARGB(255, 223, 64, 16),
          ),
        ),
      ),
    );
  }
}