# Likes

import os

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
            CREATE TABLE IF NOT EXISTS likes_usuario (
                metal_id INT NOT NULL,
                user_id VARCHAR(255) NOT NULL,
                criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                PRIMARY KEY (metal_id, user_id)
            )
            """
        )
        conexao.commit()
    finally:
        cursor.close()
        conexao.close()


def obter_user_id(dados):
    user_id = dados.get("userId", dados.get("user_id"))
    if user_id is None or not str(user_id).strip():
        return None
    return str(user_id).strip()


def obter_resumo(cursor, metal_id, user_id):
    cursor.execute("SELECT curtidas_iniciais FROM metais WHERE id = %s", (metal_id,))
    metal = cursor.fetchone()
    if metal is None:
        return None

    cursor.execute(
        "SELECT COUNT(*) FROM likes_usuario WHERE metal_id = %s",
        (metal_id,),
    )
    quantidade = cursor.fetchone()[0]

    cursor.execute(
        "SELECT 1 FROM likes_usuario WHERE metal_id = %s AND user_id = %s",
        (metal_id, user_id),
    )
    curtiu = cursor.fetchone() is not None

    return {
        "metalId": metal_id,
        "userId": user_id,
        "curtiu": curtiu,
        "curtidas": metal[0] + quantidade,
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


@app.get("/likes/<int:metal_id>")
def verificar_like(metal_id):
    user_id = request.args.get("userId", request.args.get("user_id"))
    if not user_id:
        return jsonify(erro="Informe userId na query"), 400

    conexao = conectar()
    cursor = conexao.cursor()
    try:
        resumo = obter_resumo(cursor, metal_id, str(user_id))
        if resumo is None:
            return jsonify(erro="Metal não encontrado"), 404
        return jsonify(resumo)
    finally:
        cursor.close()
        conexao.close()


@app.post("/likes/<int:metal_id>")
def adicionar_like(metal_id):
    dados = request.get_json(silent=True) or {}
    user_id = obter_user_id(dados)
    if user_id is None:
        return jsonify(erro="Informe userId no corpo JSON"), 400

    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("SELECT id FROM metais WHERE id = %s", (metal_id,))
        if cursor.fetchone() is None:
            return jsonify(erro="Metal não encontrado"), 404

        cursor.execute(
            "INSERT IGNORE INTO likes_usuario (metal_id, user_id) VALUES (%s, %s)",
            (metal_id, user_id),
        )
        inserido = cursor.rowcount == 1
        conexao.commit()

        resumo = obter_resumo(cursor, metal_id, user_id)
        return jsonify(resumo), 201 if inserido else 200
    finally:
        cursor.close()
        conexao.close()


@app.delete("/likes/<int:metal_id>")
def remover_like(metal_id):
    dados = request.get_json(silent=True) or {}
    user_id = obter_user_id(dados)
    if user_id is None:
        return jsonify(erro="Informe userId no corpo JSON"), 400

    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("SELECT id FROM metais WHERE id = %s", (metal_id,))
        if cursor.fetchone() is None:
            return jsonify(erro="Metal não encontrado"), 404

        cursor.execute(
            "DELETE FROM likes_usuario WHERE metal_id = %s AND user_id = %s",
            (metal_id, user_id),
        )
        conexao.commit()
        return jsonify(obter_resumo(cursor, metal_id, user_id))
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