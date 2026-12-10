const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const fs = require('fs');
const os = require('os');
const path = require('path');

const app = express();
app.use(cors()); // permite que la app de Flutter le hable al servidor
app.use(express.json()); // para leer el JSON que manda la app

// Sirve la app de Flutter ya compilada (carpeta build/web del proyecto)
app.use(express.static(path.join(__dirname, '..', 'build', 'web')));

// El archivo físico donde se guardan los usuarios
const carpeta = path.join(__dirname, 'data');
const archivo = path.join(carpeta, 'usuarios.json');

// Lee el archivo JSON y lo convierte a lista
function leerUsuarios() {
  if (!fs.existsSync(archivo)) return [];
  const texto = fs.readFileSync(archivo, 'utf8');
  if (texto.trim() === '') return [];
  return JSON.parse(texto);
}

// Convierte la lista a JSON y reescribe el archivo
function guardarUsuarios(lista) {
  if (!fs.existsSync(carpeta)) fs.mkdirSync(carpeta, { recursive: true });
  fs.writeFileSync(archivo, JSON.stringify(lista, null, 2));
}

// CREAR CUENTA
app.post('/registro', (req, res) => {
  const { nombre, contrasena } = req.body;

  if (!nombre || !contrasena) {
    return res.status(400).json({ mensaje: 'Llena usuario y contraseña' });
  }

  const usuarios = leerUsuarios();

  if (usuarios.some((u) => u.nombre === nombre)) {
    return res.status(409).json({ mensaje: 'Ese usuario ya existe' });
  }

  // La contraseña se guarda hasheada con bcrypt, nunca en texto normal
  const passwordHash = bcrypt.hashSync(contrasena, 10);
  usuarios.push({ nombre, passwordHash });
  guardarUsuarios(usuarios);

  console.log('Usuario creado:', nombre);
  res.status(201).json({ mensaje: 'Cuenta creada' });
});

// INICIAR SESIÓN
app.post('/login', (req, res) => {
  const { nombre, contrasena } = req.body;

  const usuarios = leerUsuarios();
  const usuario = usuarios.find((u) => u.nombre === nombre);

  const correcto =
    usuario !== undefined && bcrypt.compareSync(contrasena || '', usuario.passwordHash);

  console.log('Login de', nombre, '->', correcto ? 'correcto' : 'incorrecto');
  res.status(correcto ? 200 : 401).json({ correcto });
});

// '0.0.0.0' permite que el iPhone (misma Wi-Fi) llegue al servidor
app.listen(3000, '0.0.0.0', () => {
  console.log('Servidor listo en http://localhost:3000');
  console.log('Usuarios se guardan en:', archivo);

  // Muestra las direcciones para abrir desde el iPhone
  const redes = os.networkInterfaces();
  for (const nombre of Object.keys(redes)) {
    for (const r of redes[nombre]) {
      if (r.family === 'IPv4' && !r.internal) {
        console.log('Abre en el iPhone: http://' + r.address + ':3000   (' + nombre + ')');
      }
    }
  }
});