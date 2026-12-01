# Comentários

import os
from datetime import datetime, timezone

import mysql.connector
from flask import Flask, jsonify, request
from flask_cors import CORS

app = Flask(__name__)
CORS(app)


def conectar():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "banco"),
        port=int(os.getenv("DB_PORT", "3306")),
        database=os.getenv("DB_NAME", "scametal"),
        user=os.getenv("DB_USER", "scametal"),
        password=os.getenv("DB_PASSWORD", "scametal_dev"),
        connection_timeout=10,
    )


def inicializar_tabelas():
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute(
            """
            CREATE TABLE IF NOT EXISTS comentarios (
                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                metal_id INT NOT NULL,
                user_id VARCHAR(255),
                email VARCHAR(255) NOT NULL,
                nome VARCHAR(150) NOT NULL,
                data_hora DATETIME NOT NULL,
                conteudo TEXT NOT NULL,
                INDEX idx_comentarios_metal_id_id (metal_id, id)
            )
            """
        )
        conexao.commit()
    finally:
        cursor.close()
        conexao.close()


def formatar_comentario(linha):
    data = linha["data_hora"].replace(tzinfo=timezone.utc)
    return {
        "_id": linha["id"],
        "metalId": linha["metal_id"],
        "user": {
            "userId": linha["user_id"],
            "email": linha["email"],
            "name": linha["nome"],
        },
        "datetime": data.isoformat(timespec="seconds"),
        "content": linha["conteudo"],
    }


@app.get("/health")
def health():
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("SELECT 1")
        return jsonify(status="ok")
    finally:
        cursor.close()
        conexao.close()


@app.get("/comentarios/<int:metal_id>")
def listar_comentarios(metal_id):
    try:
        limite = int(request.args.get("limite", "20"))
        ultimo_id = request.args.get("ultimo_id")
        ultimo_id = int(ultimo_id) if ultimo_id is not None else None
    except ValueError:
        return jsonify(erro="limite e ultimo_id devem ser números inteiros"), 400

    if limite < 1 or limite > 100:
        return jsonify(erro="limite deve estar entre 1 e 100"), 400
    if ultimo_id is not None and ultimo_id < 1:
        return jsonify(erro="ultimo_id deve ser positivo"), 400

    conexao = conectar()
    cursor = conexao.cursor(dictionary=True)
    try:
        if ultimo_id is None:
            cursor.execute(
                """
                SELECT * FROM comentarios
                WHERE metal_id = %s
                ORDER BY id DESC
                LIMIT %s
                """,
                (metal_id, limite),
            )
        else:
            cursor.execute(
                """
                SELECT * FROM comentarios
                WHERE metal_id = %s AND id < %s
                ORDER BY id DESC
                LIMIT %s
                """,
                (metal_id, ultimo_id, limite),
            )

        comentarios = [
            formatar_comentario(linha) for linha in cursor.fetchall()
        ]
        proximo_id = comentarios[-1]["_id"] if len(comentarios) == limite else None
        return jsonify(comentarios=comentarios, proximo_ultimo_id=proximo_id)
    finally:
        cursor.close()
        conexao.close()


@app.post("/comentarios")
def adicionar_comentario():
    dados = request.get_json(silent=True)
    if not isinstance(dados, dict):
        return jsonify(erro="Envie um objeto JSON"), 400

    try:
        metal_id = int(dados.get("metalId"))
    except (TypeError, ValueError):
        return jsonify(erro="metalId deve ser um número inteiro"), 400

    usuario = dados.get("user")
    conteudo = dados.get("content")

    if not isinstance(usuario, dict):
        return jsonify(erro="user é obrigatório"), 400

    email = usuario.get("email")
    nome = usuario.get("name")
    user_id = usuario.get("userId")

    if not isinstance(email, str) or not email.strip():
        return jsonify(erro="user.email é obrigatório"), 400
    if not isinstance(nome, str) or not nome.strip():
        return jsonify(erro="user.name é obrigatório"), 400
    if not isinstance(conteudo, str) or not conteudo.strip():
        return jsonify(erro="content não pode ficar vazio"), 400
    if len(conteudo) > 5000:
        return jsonify(erro="content excede 5000 caracteres"), 400

    data_hora = datetime.now(timezone.utc).replace(tzinfo=None)
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute(
            """
            INSERT INTO comentarios
                (metal_id, user_id, email, nome, data_hora, conteudo)
            VALUES (%s, %s, %s, %s, %s, %s)
            """,
            (
                metal_id,
                str(user_id) if user_id is not None else None,
                email.strip(),
                nome.strip(),
                data_hora,
                conteudo.strip(),
            ),
        )
        conexao.commit()

        comentario = {
            "_id": cursor.lastrowid,
            "metalId": metal_id,
            "user": {
                "userId": user_id,
                "email": email.strip(),
                "name": nome.strip(),
            },
            "datetime": data_hora.replace(tzinfo=timezone.utc).isoformat(
                timespec="seconds"
            ),
            "content": conteudo.strip(),
        }
        return jsonify(comentario), 201
    finally:
        cursor.close()
        conexao.close()


@app.delete("/comentarios/<int:comentario_id>")
def remover_comentario(comentario_id):
    dados = request.get_json(silent=True) or {}
    email = dados.get("email")

    if not isinstance(email, str) or not email.strip():
        return jsonify(erro="Informe o email do autor no corpo JSON"), 400

    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute(
            "DELETE FROM comentarios WHERE id = %s AND email = %s",
            (comentario_id, email.strip()),
        )
        conexao.commit()
        if cursor.rowcount == 0:
            return jsonify(erro="Comentário não encontrado ou não pertence ao usuário"), 404
        return jsonify(removido=True)
    finally:
        cursor.close()
        conexao.close()


@app.errorhandler(mysql.connector.Error)
def erro_mysql(erro):
    app.logger.error("Erro ao acessar MySQL: %s", erro)
    return jsonify(erro="Erro ao acessar o banco de dados"), 503


inicializar_tabelas()

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)