from flask import Flask, request, jsonify, render_template,send_from_directory
import pyodbc
import os
import bcrypt
import requests
app = Flask(__name__)

# 👇 función para conectarte a SQL Server
def get_connection():
    return pyodbc.connect(
        'DRIVER={SQL Server};'
        'SERVER=DESKTOP-BO7TRKH\\SQLEXPRESS;'
        'DATABASE=AstronomiaKids;'
        'UID=ricardoambrocio159;' # 👈 tu usuario SQL Server 'PWD=123456789' # 👈 tu contraseña 
        'PWD=123456789'  
    )

@app.route('/')
def login_page():
    return render_template('login.html')

@app.route('/register')
def register_page():
    return render_template('register.html')

@app.route("/register", methods=["POST"])

def register():
    try:
        data = request.get_json()
        email = data.get("email")
        password = data.get("password")
        nickname = data.get("nickname") 
        rol = data.get("rol") 
        print(f"DEBUG: NickName recibido: {nickname}")
        print(f"DEBUG: Email recibido: {email}")
        print(f"DEBUG: Password recibido: {password}")
        print(f"DEBUG: Rol recibido: {rol}")
        
        if not email or not password:
            return jsonify({"success": False, "error": "Faltan datos"}), 400
        hashed_password = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
        hashed_password_str = hashed_password.decode('utf-8')
        print(f"DEBUG: Hash recibido: {hashed_password}")
        

        conn = get_connection()
        cursor = conn.cursor()

        # 👇 validamos si el correo ya existe
        cursor.execute("SELECT COUNT(*) FROM Usuarios WHERE Email = ?", (email,))
        if cursor.fetchone()[0] > 0:
            return jsonify({"success": False, "error": "El correo ya está registrado"}), 400

        # 👇 insertamos usuario
        cursor.execute(
            "INSERT INTO Usuarios (Email, PasswordHash, Nickname, Rol) VALUES (?, ?, ?, ?)",
            (email, hashed_password_str,nickname,rol)  # ⚠️ en producción deberías guardar la contraseña hasheada
        )
        conn.commit()

        return jsonify({"success": True})
    except Exception as e:
        print("Error en backend:", e)
        return jsonify({"success": False, "error": str(e)}), 500
 

@app.route('/AstroKids')
def astrokids_page():
    return render_template('AstroKids.html')
  
    
@app.route("/login", methods=["POST"])
def login():
    try:
        data = request.get_json()
        email = data.get("email")
        password = data.get("password")

        if not email or not password:
            return jsonify({"success": False, "error": "Faltan datos"}), 400

        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("SELECT PasswordHash, Nickname, Rol FROM Usuarios WHERE Email = ?", (email,))
        row = cursor.fetchone()

        if not row:
            return jsonify({"success": False, "error": "Usuario no encontrado"}), 404

        stored_hash, nickname, rol = row

        # Validar contraseña
        if bcrypt.checkpw(password.encode("utf-8"), stored_hash.encode("utf-8")):
            return jsonify({"success": True, "message": f"Bienvenido {nickname}", "rol": rol})
        else:
            return jsonify({"success": False, "error": "Contraseña incorrecta"}), 401

    except Exception as e:
        print("Error en backend:", e)
        return jsonify({"success": False, "error": str(e)}), 500
    
# 🟢 Variable global para historial (memoria simple)
chat_history = []

@app.route("/chatbot", methods=["POST"])
def chatbot():
    global chat_history
    try:
        data = request.get_json()
        prompt = data.get("message")  # lo que el niño escribe en la app

        if not prompt:
            return jsonify({"success": False, "error": "Falta el mensaje"}), 400

        # Guardamos el mensaje del niño en el historial
        chat_history.append({"role": "user", "content": prompt})

        # Construimos el prompt con historial
        full_prompt = (
            "Eres AstroBot 🤖🌌, un tutor divertido de astronomía para niños. "
            "Responde siempre con frases cortas, fáciles de entender, coherentes con la conversación, "
            "y usa algunos emojis relacionados con el espacio.\n\n"
        )

        for m in chat_history[-6:]:  # solo tomamos las últimas 6 interacciones
            role = "Niño" if m["role"] == "user" else "AstroBot"
            full_prompt += f"{role}: {m['content']}\n"

        # 🔹 Llamada al servidor Ollama en local
        response = requests.post(
            "http://localhost:11434/api/generate",
            json={
                "model": "llama3.1",
                "prompt": full_prompt,
                "options": {
                    "temperature": 0.5,   # controla creatividad
                    "num_predict": 100    # límite de tokens (~respuesta corta)
                }
            },
            stream=True
        )

        respuesta = ""
        for line in response.iter_lines():
            if line:
                try:
                    data_line = line.decode("utf-8")
                    if '"response":"' in data_line:
                        parte = data_line.split('"response":"')[1].split('"')[0]
                        respuesta += parte
                except:
                    continue

        # Limpieza de texto
        limpio = respuesta.strip()
        limpio = limpio.replace("\\n", "\n").replace("\\", "")

        # Guardamos la respuesta en historial
        chat_history.append({"role": "assistant", "content": limpio})

        return jsonify({"success": True, "answer": limpio})
    except Exception as e:
        print("Error en chatbot:", e)
        return jsonify({"success": False, "error": str(e)}), 500


if __name__ == "__main__":
    app.run(debug=True, port=5000)
