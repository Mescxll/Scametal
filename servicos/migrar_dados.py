import json
import os
from datetime import datetime, timezone

import mysql.connector


def conectar():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST", "banco"),
        port=int(os.getenv("DB_PORT", "3306")),
        database=os.getenv("DB_NAME", "scametal"),
        user=os.getenv("DB_USER", "scametal"),
        password=os.getenv("DB_PASSWORD", "scametal_dev"),
        connection_timeout=10,
    )


def carregar_json(caminho):
    with open(caminho, encoding="utf-8") as arquivo:
        return json.load(arquivo)


def normalizar_data(valor):
    if valor.endswith("-0300-0300"):
        valor = valor[:-5]

    data = datetime.fromisoformat(valor.replace("Z", "+00:00"))
    if data.tzinfo is None:
        data = data.replace(tzinfo=timezone.utc)

    return data.astimezone(timezone.utc).replace(tzinfo=None)


def migrar():
    metais = carregar_json("/dados/metais.json")
    comentarios = carregar_json("/dados/comentarios.json")["comentarios"]
    sugestoes = carregar_json("/dados/sugestoes.json")["sugestoes"]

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

        for item in metais:
            metal = item["metal"]
            cursor.execute(
                """
                INSERT IGNORE INTO metais (
                    id, nome, poder_alomantico, poder_feruquemico,
                    tipo_alomantico, categoria, possui_liga, liga,
                    imagem, curtidas_iniciais
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                """,
                (
                    item["id"],
                    metal["nome"],
                    metal["poderAlomantico"],
                    metal["poderFeruquemico"],
                    metal["tipoAlomantico"],
                    metal["categoria"],
                    json.dumps(metal["possuiLiga"], ensure_ascii=False),
                    json.dumps(metal["liga"], ensure_ascii=False),
                    json.dumps(metal["imagem"], ensure_ascii=False),
                    item.get("curtidas", 0),
                ),
            )

        for item in comentarios:
            usuario = item["user"]
            user_id = usuario.get("userId")
            cursor.execute(
                """
                INSERT IGNORE INTO comentarios (
                    id, metal_id, user_id, email, nome, data_hora, conteudo
                ) VALUES (%s, %s, %s, %s, %s, %s, %s)
                """,
                (
                    item["_id"],
                    item["metalId"],
                    str(user_id) if user_id is not None else None,
                    usuario["email"],
                    usuario["name"],
                    normalizar_data(item["datetime"]),
                    item["content"],
                ),
            )

        for item in sugestoes:
            cursor.execute(
                """
                INSERT IGNORE INTO sugestoes (
                    id, metal1, percentual1, metal2, percentual2, usuario
                ) VALUES (%s, %s, %s, %s, %s, %s)
                """,
                (
                    item["id"],
                    item["metal1"],
                    item["percentual1"],
                    item["metal2"],
                    item["percentual2"],
                    item["usuario"],
                ),
            )

        conexao.commit()

        for tabela in ("metais", "comentarios", "likes_usuario", "sugestoes"):
            cursor.execute(f"SELECT COUNT(*) FROM {tabela}")
            print(f"{tabela}: {cursor.fetchone()[0]} registros")
    finally:
        cursor.close()
        conexao.close()


if __name__ == "__main__":
    migrar()