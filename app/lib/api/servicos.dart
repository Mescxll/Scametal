// ignore_for_file: constant_identifier_names
import "dart:convert";

import "package:http/http.dart" as http;
import "package:scametal/usuario.dart";

const URL_SERVICOS = "http://127.0.0.1";

const URL_METAIS = "$URL_SERVICOS:5010";
const URL_COMENTARIOS = "$URL_SERVICOS:5011";
const URL_LIKES = "$URL_SERVICOS:5012";
const URL_SUGESTOES = "$URL_SERVICOS:5013";
const URL_ARQUIVOS = "$URL_SERVICOS:5014";

enum Resultado { sucesso, erro }

class ServicoMetais {
  Future<Map<String, dynamic>> getMetais(
    int pagina,
    int tamanhoPagina,
  ) async {
    final uri = Uri.parse("$URL_METAIS/metais").replace(
      queryParameters: {
        "page": "$pagina",
        "limite": "$tamanhoPagina",
      },
    );

    final resposta = await http.get(uri);

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao buscar metais: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }

  Future<Map<String, dynamic>> getMetaisApos(
    int ultimoId,
    int tamanhoPagina, {
    String? busca,
  }) async {
    final parametros = <String, String>{
      "ultimo_id": "$ultimoId",
      "limite": "$tamanhoPagina",
    };

    if (busca != null && busca.trim().isNotEmpty) {
      parametros["busca"] = busca.trim();
    }

    final uri = Uri.parse("$URL_METAIS/metais").replace(
      queryParameters: parametros,
    );

    final resposta = await http.get(uri);

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao buscar metais: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }

  Future<Map<String, dynamic>> getMetal(int idMetal) async {
    final resposta = await http.get(
      Uri.parse("$URL_METAIS/metais/$idMetal"),
    );

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao buscar metal: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }
}

class ServicoComentarios {
  Future<Map<String, dynamic>> getComentarios(
    int idMetal,
    int? ultimoId,
    int tamanhoPagina,
  ) async {
    final parametros = <String, String>{
      "limite": "$tamanhoPagina",
    };

    if (ultimoId != null) {
      parametros["ultimo_id"] = "$ultimoId";
    }

    final uri = Uri.parse(
      "$URL_COMENTARIOS/comentarios/$idMetal",
    ).replace(queryParameters: parametros);

    final resposta = await http.get(uri);

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao buscar comentários: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }

  Future<dynamic> adicionar(
    int idMetal,
    Usuario usuario,
    String comentario,
  ) async {
    final resposta = await http.post(
      Uri.parse("$URL_COMENTARIOS/comentarios"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "metalId": idMetal,
        "user": {
          "userId": usuario.email,
          "email": usuario.email,
          "name": usuario.nome,
        },
        "content": comentario,
      }),
    );

    return resposta.statusCode == 201
        ? Resultado.sucesso
        : Resultado.erro;
  }

  Future<dynamic> remover(
    int idComentario,
    Usuario usuario,
  ) async {
    final resposta = await http.delete(
      Uri.parse("$URL_COMENTARIOS/comentarios/$idComentario"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": usuario.email}),
    );

    return resposta.statusCode == 200
        ? Resultado.sucesso
        : Resultado.erro;
  }
}

class ServicoCurtidas {
  Future<bool> curtiu(Usuario usuario, int idMetal) async {
    final uri = Uri.parse("$URL_LIKES/likes/$idMetal").replace(
      queryParameters: {"userId": usuario.email},
    );

    final resposta = await http.get(uri);

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao consultar curtida: ${resposta.body}");
    }

    final resultado = jsonDecode(resposta.body);
    return resultado["curtiu"] as bool;
  }

  Future<Map<String, dynamic>> curtir(
    Usuario usuario,
    int idMetal,
  ) async {
    final resposta = await http.post(
      Uri.parse("$URL_LIKES/likes/$idMetal"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": usuario.email}),
    );

    if (resposta.statusCode != 200 && resposta.statusCode != 201) {
      throw Exception("Erro ao curtir metal: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }

  Future<Map<String, dynamic>> descurtir(
    Usuario usuario,
    int idMetal,
  ) async {
    final resposta = await http.delete(
      Uri.parse("$URL_LIKES/likes/$idMetal"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"userId": usuario.email}),
    );

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao remover curtida: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }
}

class ServicoSugestoes {
  Future<Map<String, dynamic>> getSugestoes(
    int pagina,
    int tamanhoPagina,
  ) async {
    final uri = Uri.parse("$URL_SUGESTOES/sugestoes").replace(
      queryParameters: {
        "page": "$pagina",
        "limite": "$tamanhoPagina",
      },
    );

    final resposta = await http.get(uri);

    if (resposta.statusCode != 200) {
      throw Exception("Erro ao buscar sugestões: ${resposta.body}");
    }

    return jsonDecode(resposta.body);
  }

  Future<dynamic> adicionar({
    required String metal1,
    required int percentual1,
    required String metal2,
    required int percentual2,
    required Usuario usuario,
  }) async {
    final resposta = await http.post(
      Uri.parse("$URL_SUGESTOES/sugestoes"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "metal1": metal1,
        "percentual1": percentual1,
        "metal2": metal2,
        "percentual2": percentual2,
        "usuario": usuario.nome,
      }),
    );

    return resposta.statusCode == 201
        ? Resultado.sucesso
        : Resultado.erro;
  }
}

String formatarURLArquivo(String nomeArquivo) {
  return "$URL_ARQUIVOS/${Uri.encodeComponent(nomeArquivo)}";
}