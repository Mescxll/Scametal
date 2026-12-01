# Sugestões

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
            CREATE TABLE IF NOT EXISTS sugestoes (
                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                metal1 VARCHAR(150) NOT NULL,
                percentual1 TINYINT NOT NULL,
                metal2 VARCHAR(150) NOT NULL,
                percentual2 TINYINT NOT NULL,
                usuario VARCHAR(150) NOT NULL
            )
            """
        )
        conexao.commit()
    finally:
        cursor.close()
        conexao.close()


def formatar_sugestao(linha):
    return {
        "id": linha["id"],
        "metal1": linha["metal1"],
        "percentual1": linha["percentual1"],
        "metal2": linha["metal2"],
        "percentual2": linha["percentual2"],
        "usuario": linha["usuario"],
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


@app.get("/sugestoes")
def listar_sugestoes():
    try:
        pagina = int(request.args.get("page", "1"))
        limite = int(request.args.get("limite", "20"))
    except ValueError:
        return jsonify(erro="page e limite devem ser números inteiros"), 400

    if pagina < 1 or limite < 1 or limite > 100:
        return jsonify(erro="page deve ser positivo e limite deve estar entre 1 e 100"), 400

    conexao = conectar()
    cursor = conexao.cursor(dictionary=True)
    try:
        cursor.execute("SELECT COUNT(*) AS total FROM sugestoes")
        total = cursor.fetchone()["total"]

        cursor.execute(
            """
            SELECT * FROM sugestoes
            ORDER BY id DESC
            LIMIT %s OFFSET %s
            """,
            (limite, (pagina - 1) * limite),
        )
        sugestoes = [formatar_sugestao(linha) for linha in cursor.fetchall()]
        return jsonify(
            sugestoes=sugestoes,
            pagina=pagina,
            limite=limite,
            total=total,
        )
    finally:
        cursor.close()
        conexao.close()


@app.post("/sugestoes")
def adicionar_sugestao():
    dados = request.get_json(silent=True)
    if not isinstance(dados, dict):
        return jsonify(erro="Envie um objeto JSON"), 400

    metal1 = dados.get("metal1")
    metal2 = dados.get("metal2")
    usuario = dados.get("usuario")

    try:
        percentual1 = int(dados.get("percentual1"))
        percentual2 = int(dados.get("percentual2"))
    except (TypeError, ValueError):
        return jsonify(erro="Os percentuais devem ser números inteiros"), 400

    if not all(
        isinstance(valor, str) and valor.strip()
        for valor in (metal1, metal2, usuario)
    ):
        return jsonify(erro="metal1, metal2 e usuario são obrigatórios"), 400
    if metal1.strip().casefold() == metal2.strip().casefold():
        return jsonify(erro="Escolha dois metais diferentes"), 400
    if not 1 <= percentual1 <= 99 or not 1 <= percentual2 <= 99:
        return jsonify(erro="Cada percentual deve estar entre 1 e 99"), 400
    if percentual1 + percentual2 != 100:
        return jsonify(erro="A soma dos percentuais deve ser 100"), 400

    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute(
            """
            INSERT INTO sugestoes
                (metal1, percentual1, metal2, percentual2, usuario)
            VALUES (%s, %s, %s, %s, %s)
            """,
            (
                metal1.strip(),
                percentual1,
                metal2.strip(),
                percentual2,
                usuario.strip(),
            ),
        )
        conexao.commit()

        sugestao = {
            "id": cursor.lastrowid,
            "metal1": metal1.strip(),
            "percentual1": percentual1,
            "metal2": metal2.strip(),
            "percentual2": percentual2,
            "usuario": usuario.strip(),
        }
        return jsonify(sugestao), 201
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