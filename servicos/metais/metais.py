# Metais

import json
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
            CREATE TABLE IF NOT EXISTS metais (
                id INT PRIMARY KEY,
                nome VARCHAR(150) NOT NULL UNIQUE,
                poder_alomantico TEXT NOT NULL,
                poder_feruquemico TEXT NOT NULL,
                tipo_alomantico VARCHAR(150) NOT NULL,
                categoria VARCHAR(100) NOT NULL,
                possui_liga JSON NOT NULL,
                liga JSON,
                imagem JSON NOT NULL,
                curtidas_iniciais INT NOT NULL DEFAULT 0
            )
            """
        )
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


def decodificar_json(valor):
    if isinstance(valor, (str, bytes, bytearray)):
        return json.loads(valor)
    return valor


def formatar_metal(linha):
    return {
        "id": linha["id"],
        "metal": {
            "nome": linha["nome"],
            "poderAlomantico": linha["poder_alomantico"],
            "poderFeruquemico": linha["poder_feruquemico"],
            "tipoAlomantico": linha["tipo_alomantico"],
            "categoria": linha["categoria"],
            "possuiLiga": decodificar_json(linha["possui_liga"]),
            "liga": decodificar_json(linha["liga"]),
            "imagem": decodificar_json(linha["imagem"]),
        },
        "curtidas": linha["curtidas"],
    }


@app.get("/health")
def health():
    conexao = conectar()
    cursor = conexao.cursor()
    try:
        cursor.execute("SELECT 1")
        cursor.fetchone()
        return jsonify(status="ok")
    finally:
        cursor.close()
        conexao.close()


@app.get("/metais")
def listar_metais():
    try:
        pagina = int(request.args.get("page", "1"))
        limite = int(request.args.get("limite", "10"))
    except ValueError:
        return jsonify(erro="page e limite devem ser números inteiros"), 400

    busca = request.args.get("busca", request.args.get("q", "")).strip()

    if pagina < 1 or limite < 1 or limite > 100:
        return jsonify(erro="page deve ser positivo e limite deve estar entre 1 e 100"), 400

    condicao = "WHERE m.nome LIKE %s" if busca else ""
    parametros = [f"%{busca}%"] if busca else []

    conexao = conectar()
    cursor = conexao.cursor(dictionary=True)
    try:
        cursor.execute(
            f"SELECT COUNT(*) AS total FROM metais AS m {condicao}",
            parametros,
        )
        total = cursor.fetchone()["total"]

        cursor.execute(
            f"""
            SELECT
                m.*,
                m.curtidas_iniciais + COUNT(l.user_id) AS curtidas
            FROM metais AS m
            LEFT JOIN likes_usuario AS l ON l.metal_id = m.id
            {condicao}
            GROUP BY m.id
            ORDER BY m.id
            LIMIT %s OFFSET %s
            """,
            parametros + [limite, (pagina - 1) * limite],
        )
        metais = [formatar_metal(linha) for linha in cursor.fetchall()]
        return jsonify(
            metais=metais,
            pagina=pagina,
            limite=limite,
            total=total,
        )
    finally:
        cursor.close()
        conexao.close()


@app.get("/metais/<int:metal_id>")
def buscar_metal(metal_id):
    conexao = conectar()
    cursor = conexao.cursor(dictionary=True)
    try:
        cursor.execute(
            """
            SELECT
                m.*,
                m.curtidas_iniciais + COUNT(l.user_id) AS curtidas
            FROM metais AS m
            LEFT JOIN likes_usuario AS l ON l.metal_id = m.id
            WHERE m.id = %s
            GROUP BY m.id
            """,
            (metal_id,),
        )
        linha = cursor.fetchone()
        if linha is None:
            return jsonify(erro="Metal não encontrado"), 404
        return jsonify(formatar_metal(linha))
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