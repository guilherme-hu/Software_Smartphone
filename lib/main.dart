import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

String? globalToken; // Variável global para armazenar o token
String? globalEmail; // Variável global para armazenar o email
String? globalId; // Variável global para armazenar o id
bool globalClearTasks = false; // Variável global para limpar as tarefas
List globalTarefas = []; // Variável global para armazenar as tarefas


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista de Tarefas',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false, // Remover a marcação de debug
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/register': (context) => const RegistrationScreen(title: 'Register'),
        '/main': (context) => MyHomePage(
              title: 'Lista de Tarefas',
              token: globalToken!,
              email: globalEmail!,
              id: globalId!,
            ),
        '/chat': (context) => ChatScreen(
              token: globalToken!,
              id: globalId!,
            ),
        '/listadeLista': (context) => const ListadeLista(),
        '/listadechats': (context) => const ListaDeChats(), 

      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  String? _errorMessage;

  Future<void> login() async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/fazer_login');
    final Map<String, String> headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
    };
    final Map<String, String> body = {
      'email': _emailController.text,
      'senha': _senhaController.text,
    };

    final String jsonBody = json.encode(body);

    try {
      final response = await http.post(url, headers: headers, body: jsonBody);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        final String token = data['token'];
        final String email = data['email'];
        globalToken = token; // Salvar o token na variável global
        globalEmail = email; // Salvar o email na variável global 
        if (mounted) {
          Navigator.pushReplacementNamed(
            context,
            '/listadeLista',
            arguments: {'token': token, 'email': email},
          );
        }
      } else {
        setState(() {
          _errorMessage = 'Invalid email or senha';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Ocorreu um erro: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.blue[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _senhaController,
              decoration: InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: login,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[700],
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                foregroundColor: Colors.white, // Set the text color to white
              ),
              child: const Text('Login'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, required this.title});
  final String title;

  @override
  RegistrationScreenState createState() => RegistrationScreenState();
}

class RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _celularController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmsenhaController = TextEditingController();
  String? _errorMessage;


  Future<void> _register() async {
    if (_senhaController.text != _confirmsenhaController.text) {
      setState(() {
        _errorMessage = 'As senhas estão diferentes';
      });
      return;
    }

    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/registra_usuario');
    final Map<String, String> headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
    };
    final Map<String, String> body = {
      'nome': _nomeController.text,
      'email': _emailController.text,
      'celular': _celularController.text,
      'senha': _senhaController.text,
    };

    final String jsonBody = json.encode(body);

    try {
      final response = await http.post(url, headers: headers, body: jsonBody);

      if (response.statusCode == 200) {
        // Registro bem-sucedido, redirecionar para a tela de login
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Registro bem-sucedido. Por favor, faça login.')),
          );
        }
      } else if (response.statusCode == 400) {
        setState(() {
          _errorMessage = 'O email já está em uso';
        });
      } else {
        setState(() {
          _errorMessage = 'Falha no registro';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Ocorreu um erro: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Register'),
        backgroundColor: Colors.blue[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _nomeController,
                decoration: InputDecoration(
                  labelText: 'Nome',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _celularController,
                decoration: InputDecoration(
                  labelText: 'Celular',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _senhaController,
                decoration: InputDecoration(
                  labelText: 'Senha',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmsenhaController,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                obscureText: true,
              ),
              if (_errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
                const SizedBox(height: 32), // Espaço adicional abaixo dos campos de texto
                ElevatedButton(
                onPressed: _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  ),
                  padding: const EdgeInsets.symmetric(
                  horizontal: 32.0,
                  vertical: 16.0,
                  ),
                  foregroundColor: Colors.white, // Texto branco
                ),
                child: const Text('Register'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ListadeLista extends StatefulWidget {
  const ListadeLista({super.key});

  @override
  _ListadeListaState createState() => _ListadeListaState();
}

class _ListadeListaState extends State<ListadeLista> {
  final List<Map<String, dynamic>> todasListasdeTarefas = []; // Lista de dicionários
  final Set<int> _hoveredIndices = {}; // Set para armazenar os índices dos itens que estão sendo "hovered"

  @override
  void initState() {
    super.initState();
    fetch(globalEmail!, globalToken!);
  }

  Future<void> fetch(String email, String token) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        // print(responseData);
        setState(() {
          todasListasdeTarefas.clear();
          for (var data in responseData) {
            todasListasdeTarefas.add({
              'id': data['id'],
              'atributos': data['atributos'],
              'valor': data['valor'],
            });
          }

        todasListasdeTarefas.sort((a, b) => a['atributos']['indice'].compareTo(b['atributos']['indice']));
        for (int i = 0; i < todasListasdeTarefas.length; i++) {
          todasListasdeTarefas[i]['atributos']['indice'] = i;
          atualizarIndices(email, token, todasListasdeTarefas[i]['id'], i, );
        }

        });
      } else {
        print('Erro ao buscar tarefas: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Ocorreu um erro ao buscar tarefas: ${e.toString()}');
    }
  }
  
  Future<void> atualizarIndices(String email, String token, String id, int i) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2', {'id': 'eq.$id'});
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final body = json.encode({
      'email': email,
      'valor': todasListasdeTarefas.firstWhere((tarefa) => tarefa['id'] == id)['valor'],
      'atributos': {
      ...todasListasdeTarefas.firstWhere((tarefa) => tarefa['id'] == id)['atributos'],
      'indice': i,
      },
    });

        final response = await http.patch(url, headers: headers, body: body);
        if (response.statusCode != 204 && response.statusCode != 200) {
          print('Erro ao atualizar tarefa: ${response.statusCode} - ${response.body}');
        }
      }

  Future<void> novaTarefa(String email, String token, String titulo) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final body = json.encode({
      'email': email,
      'valor': [],
      'atributos': {'indice': todasListasdeTarefas.length, 'titulo': titulo},
    });

    try {
      final response = await http.post(url, headers: headers, body: body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Tarefas criadas com sucesso
        fetch(globalEmail!, globalToken!); // Atualizar a lista de tarefas
      } else {
        print('Erro ao criar tarefas: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Ocorreu um erro ao criar tarefas: ${e.toString()}');
    }
  }

  void _showNewTaskDialog() {
    final TextEditingController _taskNameController = TextEditingController(text: 'Lista de tarefas');
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Nova Lista de Tarefas'),
          content: TextField(
            controller: _taskNameController,
            decoration: const InputDecoration(hintText: 'Nome da lista'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Criar'),
              onPressed: () {
                final String titulo = _taskNameController.text.trim();
                if (titulo.isNotEmpty) {
                  novaTarefa(globalEmail!, globalToken!, titulo);
                }
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> apagar(String email, String token, String id) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2', {'id': 'eq.$id'});
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await http.delete(url, headers: headers);
      if (response.statusCode == 204) {
        // Sucesso na requisição
        fetch(email, token); // Atualizar a lista de tarefas
      } else {
        print('Erro ao apagar tarefas: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Ocorreu um erro ao apagar tarefas: ${e.toString()}');
    }
  }

  Future<void> alterarNome(String email, String token, String id, String novoTitulo) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2', {'id': 'eq.$id'});
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final body = json.encode({
      'email': email,
      'valor': todasListasdeTarefas.firstWhere((tarefa) => tarefa['id'] == id)['valor'],
      'atributos': {'titulo': novoTitulo, 'indice': todasListasdeTarefas.indexWhere((tarefa) => tarefa['id'] == id)},
    });

    try {
      final response = await http.patch(url, headers: headers, body: body);
      if (response.statusCode == 204 || response.statusCode == 200) {
        // Tarefas alteradas com sucesso
        fetch(email, token); // Atualizar a lista de tarefas
      } else {
        print('Erro ao alterar tarefas: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Ocorreu um erro ao alterar tarefas: ${e.toString()}');
    }
  }

  void _showRenameDialog(String id) {
    final TextEditingController _renameController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Renomear Tarefa'),
          content: TextField(
            controller: _renameController,
            decoration: const InputDecoration(hintText: 'Novo nome'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Renomear'),
              onPressed: () {
                alterarNome(globalEmail!, globalToken!, id, _renameController.text);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de lista de tarefas'),
        backgroundColor: Colors.blue[700],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue[700],
              ),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              child: Container(
                height: 30, // Ajuste a altura conforme necessário
                alignment: Alignment.center,
                child: const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Lista de lista de tarefas'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/listadeLista');
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Lista de Chats'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/listadechats'); // Navegar para a tela de Lista de Chats
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_comment),
              title: const Text('Iniciar outra conversa'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NovaConversaScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                globalToken = null; // Limpar o token global
                globalEmail = null; // Limpar o email global
                Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
              },
            ),
          ],
        ),
      ),
      body: ListView.builder(
        itemCount: todasListasdeTarefas.length + 1, // Adicionar 1 para o botão de nova tarefa
        itemBuilder: (context, index) {
          if (index == todasListasdeTarefas.length) {
            // Botão de nova tarefa
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: MouseRegion(
                onEnter: (_) {
                  setState(() {
                    _hoveredIndices.add(index);
                  });
                },
                onExit: (_) {
                  setState(() {
                    _hoveredIndices.remove(index);
                  });
                },
                child: GestureDetector(
                  onTap: _showNewTaskDialog,
                  child: Card(
                    elevation: _hoveredIndices.contains(index) ? 10 : 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Container(
                      height: 60, // Altura do botão
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add,
                        size: 40,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
              ),
            );
          } else {
            // Lista de tarefas
            return MouseRegion(
              onEnter: (_) {
                setState(() {
                  _hoveredIndices.add(index);
                });
              },
              onExit: (_) {
                setState(() {
                  _hoveredIndices.remove(index);
                });
              },
              child: Card(
                elevation: _hoveredIndices.contains(index) ? 10 : 5,
                color: _hoveredIndices.contains(index) ? Colors.blue[100] : Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${todasListasdeTarefas[index]['atributos']['titulo']} ',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      // Text(
                      //   'associado ao chat ${todasListasdeTarefas[index]['atributos']['indice'] + 1}',
                      //   style: const TextStyle(fontSize: 12, color: Colors.grey),
                      // ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (String value) {
                      if (value == 'renomear') {
                        _showRenameDialog(todasListasdeTarefas[index]['id']);
                      } else if (value == 'apagar') {
                        apagar(globalEmail!, globalToken!, todasListasdeTarefas[index]['id']);
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return [
                        const PopupMenuItem<String>(
                          value: 'renomear',
                          child: Text('Renomear'),
                        ),
                        const PopupMenuItem<String>(
                          value: 'apagar',
                          child: Text('Apagar'),
                        ),
                      ];
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MyHomePage(
                          title: 'Lista de Tarefas',
                          token: globalToken!,
                          email: globalEmail!,
                          id: todasListasdeTarefas[index]['id']!,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.token,
    required this.email,
    required this.id,
  });

  final String title;
  final String token;
  final String email;
  final String id;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<String> taskList = [];
  final List<String> completedTasks = [];
  final textController = TextEditingController();
  final Set<String> tasksToDelete = {};
  final Map<String, Timer> deleteTimers = {};

@override
void initState() {
  super.initState();
  _initTasks();
}

Future<void> _initTasks() async {
  await _fetchTasks();
  if (globalClearTasks) {
    await _deleteTasks();
    for (var task in globalTarefas) {
      _addTask(task);
    }
    globalClearTasks = false;
  } else {
    if (globalTarefas.isNotEmpty) {
      for (var task in globalTarefas) {
        _addTask(task);
      }
    }
  }
  globalTarefas.clear();
}

  Future<void> _fetchTasks() async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
    final Map<String, String> headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${widget.token}',
    };

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200 ) {
        var data = jsonDecode(response.body);
        List<dynamic> tasks = [];
        if (data != null && data.isNotEmpty) {
          for (var item in data) {
            if (item['id'] == widget.id) {
              tasks = item['valor'];
              break;
            }
          }
        }
        if (tasks.isNotEmpty) {
          setState(() {
            taskList.clear();
            completedTasks.clear();
            for (var task in tasks) {
              if (task['concluida']) {
                completedTasks.add(task['titulo']);
              } else {
                taskList.add(task['titulo']);
              }
            }
          });
        }
      } else if (response.statusCode == 401 && jsonDecode(response.body)['code'] == 'PGRST301') {
        // Token expirado, redirecionar para a tela de login
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('O tempo de login expirou. Por favor, faça login novamente.')),
          );
        }
      } else {
        // print('Erro ao buscar tarefas: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // print('Ocorreu um erro ao buscar tarefas: ${e.toString()}');
      // Fazer um DELETE para remover qualquer dado corrompido
      try {
        final deleteResponse = await http.delete(url, headers: headers);
        if (deleteResponse.statusCode == 204) {
          // print('Dados corrompidos removidos com sucesso');
        } else {
          // print('Erro ao remover dados corrompidos: ${deleteResponse.statusCode} - ${deleteResponse.body}');
        }
        } catch (deleteError) {
        // print('Ocorreu um erro ao remover dados corrompidos: ${deleteError.toString()}');
      }

      // Fazer um POST para criar um espaço vazio para novas tarefas
      final initBody = json.encode({
        'email': widget.email,
        'valor': [],
      });

      try {
        final postResponse = await http.post(url, headers: headers, body: initBody);
        if (postResponse.statusCode == 201 || postResponse.statusCode == 200) {
          // print('Espaço para novas tarefas criado com sucesso');
        } else {
          // print('Erro ao criar espaço para novas tarefas: ${postResponse.statusCode} - ${postResponse.body}');
        }
        } catch (postError) {
        // print('Ocorreu um erro ao criar espaço para novas tarefas: ${postError.toString()}');
      }
    }
  }

  void _addTask(String st) {
    setState(() {
      final task = st.trim();
      if (task.isNotEmpty &&
          !taskList.contains(task) &&
          !completedTasks.contains(task)) {
        taskList.insert(0, task);
        textController.clear();
      }
    });
    _saveTasks();
  }

  void _markTaskForDeletion(String task) {
    setState(() {
      tasksToDelete.add(task);
    });

    deleteTimers[task]?.cancel();

    deleteTimers[task] = Timer(const Duration(seconds: 3), () {
      if (tasksToDelete.contains(task)) {
        setState(() {
          taskList.remove(task);
          completedTasks.remove(task);
          tasksToDelete.remove(task);
          deleteTimers.remove(task);
        });
        _saveTasks();
      }
    });
  }

  void _undoDelete(String task) {
    setState(() {
      tasksToDelete.remove(task);
      deleteTimers[task]?.cancel();
      deleteTimers.remove(task);
    });
  }

  void _toggleTaskCompletion(String task) {
    setState(() {
      if (completedTasks.contains(task)) {
        completedTasks.remove(task);
        taskList.add(task);
      } else {
        taskList.remove(task);
        completedTasks.insert(0, task);
      }
    });
    _saveTasks();
  }

Future<void> _saveTasks() async {
  final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2', {'id': 'eq.${widget.id}'});
  final Map<String, String> headers = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  List<Map<String, dynamic>> tasks = [];
  for (int i = 0; i < taskList.length; i++) {
    tasks.add({
      'titulo': taskList[i],
      'concluida': false,
      'ordem': i + 1,
    });
  }
  for (int i = 0; i < completedTasks.length; i++) {
    tasks.add({
      'titulo': completedTasks[i],
      'concluida': true,
      'ordem': taskList.length + i + 1,
    });
  }

  final String jsonBody = json.encode({
    'email': widget.email,
    'valor': tasks,
  });

  try {
    final response = await http.patch(url, headers: headers, body: jsonBody);

    if (response.statusCode == 204) {
      // print('Tarefas salvas com sucesso');
      // print(response.body);
    } else if (response.statusCode == 401 && jsonDecode(response.body)['code'] == 'PGRST301') {
      // Token expirado, redirecionar para a tela de login
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('O tempo de login expirou. Por favor, faça login novamente.')),
        );
      }
    } else {
      // print('Erro ao salvar tarefas: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    // print('Ocorreu um erro: ${e.toString()}');
  }
}

Future<void> _deleteTasks() async {
      setState(() {
        taskList.clear();
        completedTasks.clear();
      });
      _saveTasks();
}

  @override
  void dispose() {
    textController.dispose();
    for (var timer in deleteTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      foregroundColor: Colors.white,
      backgroundColor: Theme.of(context).colorScheme.primary,
      title: Text(widget.title),
      actions: [
        IconButton(
          icon: const Icon(Icons.delete),
          onPressed: _deleteTasks,
        ),
      ],
    ),
    drawer: Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.blue[700],
            ),
            margin: EdgeInsets.zero,
            padding: EdgeInsets.zero,
            child: Container(
              height: 30, // Ajuste a altura conforme necessário
              alignment: Alignment.center,
              child: const Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize:20,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('Lista de lista de tarefas'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/listadeLista');
            },
          ),
          ListTile(
            leading: const Icon(Icons.chat),
            title: const Text('Lista de Chats'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/listadechats'); // Navegar para a tela de Lista de Chats
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_comment),
            title: const Text('Iniciar outra conversa'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NovaConversaScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              color: Colors.lightBlue[100],
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: textController,
                        autofocus: true,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue[300]!),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.blue[700]!),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          labelText: 'Nova Tarefa',
                        ),
                        onSubmitted: _addTask,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _addTask(textController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue[500],
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        elevation: 5,
                      ),
                      child: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ListView.builder(
                itemCount: taskList.length + completedTasks.length,
                itemBuilder: (context, index) {
                  final isCompleted = index >= taskList.length;
                  final task = isCompleted
                      ? completedTasks[index - taskList.length]
                      : taskList[index];
                  final isDeleting = tasksToDelete.contains(task);

                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Dismissible(
                      key: Key(task),
                      background: Container(
                        color: isCompleted ? Colors.orange[100] : Colors.green,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: Icon(
                              isCompleted ? Icons.undo : Icons.check,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      secondaryBackground: Container(
                        color: isDeleting ? Colors.orange[100] : Colors.red,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: Icon(
                              isDeleting ? Icons.undo : Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          _toggleTaskCompletion(task);
                        } else if (direction == DismissDirection.endToStart) {
                          if (isDeleting) {
                            _undoDelete(task);
                          } else {
                            _markTaskForDeletion(task);
                          }
                        }
                        return false; // Prevent automatic dismissal
                      },
                      child: Container(
                        color: isDeleting
                            ? Colors.red[100]
                            : (index % 2 == 0
                                ? const Color.fromARGB(255, 175, 238, 238)
                                : const Color.fromARGB(255, 142, 217, 247)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          title: Text(
                            task,
                            style: TextStyle(
                              color: isDeleting ? Colors.red : Colors.black,
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          leading: Checkbox(
                            value: isCompleted,
                            onChanged: (_) => _toggleTaskCompletion(task),
                          ),
                          trailing: isDeleting
                              ? IconButton(
                                  icon: const Icon(Icons.undo),
                                  onPressed: () => _undoDelete(task),
                                )
                              : IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _markTaskForDeletion(task),
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class ListaDeChats extends StatefulWidget {
  const ListaDeChats({super.key});

  @override
  _ListaDeChatsState createState() => _ListaDeChatsState();
}

class _ListaDeChatsState extends State<ListaDeChats> {
  final List<Map<String, dynamic>> todosChats = []; // Lista de dicionários
  final Set<int> _hoveredIndices = {}; // Set para armazenar os índices dos itens que estão sendo "hovered"


  @override
  void initState() {
    super.initState();
    fetchChats(globalEmail!, globalToken!);
  }

Future<void> fetchChats(String email, String token) async {
  final url = Uri.https('barra.cos.ufrj.br:443', '/rest/conversas');
  final headers = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  try {
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);
      print(responseData);
      setState(() {
        todosChats.clear();
        for (var data in responseData) {
          todosChats.add({
            'id': data['id'],
            'ultimaMensagem': data['ultima_alteracao'],
            'dataCriacao': data['criacao'],
            'nome': data['atributos']?['nome'] ?? '',
          });
        }
        // Ordenar os chats pela data de criação (mais antigos em cima, mais novos embaixo)
        todosChats.sort((a, b) {
          DateTime dateA = DateTime.parse(a['dataCriacao']);
          DateTime dateB = DateTime.parse(b['dataCriacao']);
          return dateA.compareTo(dateB);
        });

        // Atualizar os índices
        for (int i = 0; i < todosChats.length; i++) {
          todosChats[i]['indice'] = i + 1;
        }
      });
    } else {
      print('Erro ao buscar chats: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao buscar chats: ${e.toString()}');
  }
}

  Future<void> novoChat(String email, String token) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/cria_conversa');
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await http.post(url, headers: headers);
      if (response.statusCode == 201 || response.statusCode == 200) {
        // Chat criado com sucesso
        fetchChats(globalEmail!, globalToken!); // Atualizar a lista de chats
      } else {
        print('Erro ao criar chat: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Ocorreu um erro ao criar chat: ${e.toString()}');
    }
  }

  Future<void> apagarChat(String email, String token, String id) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/conversas', {'id': 'eq.$id'});
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await http.delete(url, headers: headers);
      if (response.statusCode == 204) {
        // Sucesso na requisição
        fetchChats(email, token); // Atualizar a lista de chats
      } else {
        print('Erro ao apagar chat: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Ocorreu um erro ao apagar chat: ${e.toString()}');
    }
  }

  Future<void> alterarNomeChat(String email, String token, String id, String novoNome) async {
  final url = Uri.https('barra.cos.ufrj.br:443', '/rest/conversas', {'id': 'eq.$id'});
  final headers = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
  final body = json.encode({
    'atributos': {'nome': novoNome},
  });

  try {
    final response = await http.patch(url, headers: headers, body: body);
    if (response.statusCode == 204 || response.statusCode == 200) {
      // Nome do chat alterado com sucesso
      fetchChats(email, token); // Atualizar a lista de chats
    } else {
      print('Erro ao alterar nome do chat: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao alterar nome do chat: ${e.toString()}');
  }
}

 void _showRenameDialog(String id) {
    final TextEditingController _renameController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Renomear Chat'),
          content: TextField(
            controller: _renameController,
            decoration: const InputDecoration(hintText: 'Novo nome'),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Renomear'),
              onPressed: () {
                alterarNomeChat(globalEmail!, globalToken!, id, _renameController.text);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  String formatTimestamp(String timestamp, String sender) {
    final year = timestamp.substring(0, 4);
    final month = timestamp.substring(5, 7);
    final day = timestamp.substring(8, 10);
    final time = timestamp.substring(11, 16);
    return '$time - $day/$month/$year';
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Chats'),
        backgroundColor: Colors.teal[700],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.teal[700],
              ),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              child: Container(
                height: 30, // Ajuste a altura conforme necessário
                alignment: Alignment.center,
                child: const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Lista de lista de tarefas'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/listadeLista');
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Lista de Chats'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/listadechats'); // Navegar para a tela de Lista de Chats
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_comment),
              title: const Text('Iniciar outra conversa'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NovaConversaScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                globalToken = null; // Limpar o token global
                globalEmail = null; // Limpar o email global
                Navigator.pushNamedAndRemoveUntil(context, '/', (Route<dynamic> route) => false);
              },
            ),
          ],
        ),
      ),
      body: ListView.builder(
        itemCount: todosChats.length + 1, // Adicionar 1 para o botão de novo chat
        itemBuilder: (context, index) {
          if (index == todosChats.length) {
            // Botão de novo chat
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              child: MouseRegion(
                onEnter: (_) {
                  setState(() {
                    _hoveredIndices.add(index);
                  });
                },
                onExit: (_) {
                  setState(() {
                    _hoveredIndices.remove(index);
                  });
                },
                child: GestureDetector(
                  onTap: () async => await novoChat(globalEmail!, globalToken!),
                  child: Card(
                    elevation: _hoveredIndices.contains(index) ? 10 : 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Container(
                      height: 60, // Altura do botão
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add,
                        size: 40,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                ),
              ),
            );
          } else {
            // Lista de chats
            return MouseRegion(
              onEnter: (_) {
                setState(() {
                  _hoveredIndices.add(index);
                });
              },
              onExit: (_) {
                setState(() {
                  _hoveredIndices.remove(index);
                });
              },
              child: Card(
                elevation: _hoveredIndices.contains(index) ? 10 : 5,
                color: _hoveredIndices.contains(index) ? Colors.teal[100] : Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        todosChats[index]['nome'].isEmpty
                            ? 'Chat ${todosChats[index]['indice']}'
                            : 'Chat ${todosChats[index]['indice']} - ${todosChats[index]['nome']}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Última mensagem: ${formatTimestamp(todosChats[index]['ultimaMensagem'], 'assistente')}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (String value) {
                      if (value == 'renomear') {
                        _showRenameDialog(todosChats[index]['id']);
                      } else if (value == 'apagar') {
                        apagarChat(globalEmail!, globalToken!, todosChats[index]['id']);
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return [
                        const PopupMenuItem<String>(
                          value: 'renomear',
                          child: Text('Renomear'),
                        ),
                        const PopupMenuItem<String>(
                          value: 'apagar',
                          child: Text('Apagar'),
                        ),
                      ];
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          token: globalToken!,
                          id: todosChats[index]['id'],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class Message {
  final String text;
  final String sender;
  final String timestamp;

  Message({required this.text, required this.sender, required this.timestamp});
}

class ChatScreen extends StatefulWidget {
  final String token;
  final String id;

  const ChatScreen({super.key, required this.token, required this.id});

  @override
  ChatScreenState createState() => ChatScreenState();
}

class ChatScreenState extends State<ChatScreen> {
  String? _errorMessage;
  final TextEditingController _messageController = TextEditingController();
  final List<Message> _messages = [];
  String id = '';
  String ua = '';
  bool isWaitingForResponse = false; // Variável de estado para controlar se o chat está esperando uma resposta
  bool hasTasks = false; // Variável de estado para indicar se o responseData contém a chave tarefas
  List<dynamic> tarefas = []; // Lista para armazenar as tarefas recebidas
  bool _dialogShown = false; // Variável de controle para verificar se o diálogo já foi exibido
  final ScrollController _scrollController = ScrollController(); // Adicione o ScrollController

  @override
  void initState() {
    super.initState();
    id = widget.id; // Inicializar o id com o valor passado pelo widget
    fetch().then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToEnd();
      });
    });
  }

  void _scrollToEnd() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.extentTotal,
        duration: const Duration(milliseconds: 3000),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> novaConversa() async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/cria_conversa');
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${widget.token}',
    };

    try {
      final response = await http.post(url, headers: headers);
      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData != null && responseData.isNotEmpty) {
          setState(() {
            id = responseData['id'] ?? '';
            ua = responseData['ultima_alteracao'] ?? '';
          });
        }
        // print('Conversa criada com sucesso!');
      } else {
        // print('Erro ao criar conversa: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // print('Ocorreu um erro ao criar conversa: ${e.toString()}');
    }
  }

  Future<void> fetch() async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/conversas');
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${widget.token}',
    };

    try {
      final response = await http.get(url, headers: headers);
      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData != null && responseData.isNotEmpty) {
          setState(() {
            for (var conversa in responseData) {
              if (conversa['id'] == widget.id) {
                ua = conversa['ultima_alteracao'] ?? '';
                _messages.clear();
                var mensagens = conversa['mensagens'];
                if (mensagens != null && mensagens is List) {
                  for (var message in mensagens) {
                    if (message != null) {
                      _messages.add(Message(
                        text: message['conteudo'] ?? '',
                        sender: message['papel'] ?? '',
                        timestamp: ua,
                      ));
                    }
                  }
                }
                break;
              }
            }
          });
          _scrollToEnd(); // Rolar para o final após carregar as mensagens
        } else {
          await novaConversa();
          fetch(); // Fetch again after creating a new conversation
        }
      } else if (response.statusCode == 401 && jsonDecode(response.body)['code'] == 'PGRST301') {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('O tempo de login expirou. Por favor, faça login novamente.')),
          );
        }
      }
    } catch (e) {
      // print('Ocorreu um erro ao buscar conversas: ${e.toString()}');
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.length > 140) {
      setState(() {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('A resposta pode ter no máximo 140 caracteres'),
          ),
        );
      });
      return;
    }

    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A resposta não pode estar vazia'),
        ),
      );
      return;
    } else if (message.isNotEmpty) {
      setState(() {
        _messages.add(Message(text: message, sender: 'usuario', timestamp: ua));
        _errorMessage = null; // Clear any previous error message
        isWaitingForResponse = true; // Definir como esperando resposta
        _messages.add(Message(text: '...', sender: 'assistente', timestamp: ua)); // Adicionar balão de três pontos
      });
      _messageController.clear();
      _scrollToEnd(); // Rolar para o final após enviar a mensagem do usuário

      final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/envia_resposta');
      final headers = {
        'accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${widget.token}',
      };
      final body = json.encode({
        'conversa_id': id,
        'resposta': message,
      });

      try {
        final response = await http.post(url, headers: headers, body: body);
        if (response.statusCode == 200) {
          var responseData = json.decode(response.body);
          if (responseData != null && responseData.isNotEmpty) {
            setState(() {
              // print(responseData);
              _messages.removeLast(); // Remover balão de três pontos

              if (responseData.containsKey('tarefas')) {
                hasTasks = true;
                tarefas = responseData['tarefas'];
                _messages.add(Message(
                  text: 'Recebi uma lista de tarefas. O que você gostaria de fazer?',
                  sender: 'assistente',
                  timestamp: ua,
                ));
              } else if (responseData.containsKey('pergunta')) {
                var mensagens = responseData['mensagens'];
                if (mensagens != null && mensagens is List) {
                  for (var message in mensagens) {
                    if (message != null && message is Map) {
                      _messages.add(Message(
                        text: message['conteudo'] ?? '',
                        sender: message['papel'] ?? '',
                        timestamp: ua,
                      ));
                    }
                  }
                }
              }
              isWaitingForResponse = false; // Definir como não esperando resposta
            });
            _scrollToEnd(); // Rolar para o final após receber a resposta da API
          }
        } else if (response.statusCode == 401 && jsonDecode(response.body)['code'] == 'PGRST301') {
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('O tempo de login expirou. Por favor, faça login novamente.')),
            );
          }
        } else {
          // print('Erro ao enviar mensagem: ${response.statusCode} - ${response.body}');
        }
      } catch (e) {
        // print('Ocorreu um erro ao enviar mensagem: ${e.toString()}');
      }
    }
    fetch();
  }


  void _handleTaskResponse(String resp) {
  if (resp == '1') {
    // Continuar o chat
    setState(() {
      _messages.add(Message(text: 'Continuando o chat...', sender: 'assistente', timestamp: ua));
      hasTasks = false;
    });
  } else if (resp == '2' || resp == '3') {
    // Buscar as listas de tarefas e abrir o diálogo de seleção
    fetchListasDeTarefas(resp);
  }
}

Future<void> fetchListasDeTarefas(String resp) async {
  final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
  final headers = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $globalToken',
  };

  try {
    final response = await http.get(url, headers: headers);
    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);
      List<Map<String, String>> listas = [];
      for (var data in responseData) {
        listas.add({
          'id': data['id'],
          'titulo': data['atributos']['titulo'],
        });
      }
      _showListaSelectionDialog(resp, listas);
    } else {
      print('Erro ao buscar listas de tarefas: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao buscar listas de tarefas: ${e.toString()}');
  }
}

void _showListaSelectionDialog(String response, List<Map<String, String>> listas) {
  final TextEditingController _newListController = TextEditingController();
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Selecione uma lista de tarefas ou crie uma nova'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...listas.map((lista) {
              return ListTile(
                title: Text(lista['titulo']!),
                onTap: () {
                  Navigator.of(context).pop();
                  if (response == '2') {
                    globalClearTasks = true;
                  } else if (response == '3') {
                    globalClearTasks = false;
                  }
                  globalTarefas = tarefas;
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MyHomePage(
                        title: 'Lista de Tarefas',
                        token: widget.token,
                        email: globalEmail!,
                        id: lista['id']!,
                      ),
                    ),
                  );
                },
              );
            }).toList(),
            const Divider(),
            TextField(
              controller: _newListController,
              decoration: const InputDecoration(hintText: 'Nome da nova lista'),
            ),
            ElevatedButton(
              onPressed: () {
                final String titulo = _newListController.text.trim();
                if (titulo.isNotEmpty) {
                  Navigator.of(context).pop();
                  _createNewTaskList(response, titulo);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Criar Nova Lista'),
            ),
          ],
        ),
      );
    },
  );
}


Future<void> _createNewTaskList(String resp, String titulo) async {
  // Primeiro, fazer o fetch para obter o tamanho atual da lista
  final fetchUrl = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
  final fetchHeaders = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $globalToken',
  };

  try {
    final fetchResponse = await http.get(fetchUrl, headers: fetchHeaders);
    if (fetchResponse.statusCode == 200) {
      var fetchData = json.decode(fetchResponse.body);
      int currentLength = fetchData.length;

      // Agora, criar a nova lista de tarefas com o índice correto
      final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
      final headers = {
        'accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $globalToken',
      };
      final body = json.encode({
        'email': globalEmail,
        'valor': [],
        'atributos': {'indice': currentLength, 'titulo': titulo},
      });

      try {
        final response = await http.post(url, headers: headers, body: body);
        if (response.statusCode == 201 || response.statusCode == 200) {
            // Fazer um novo fetch para pegar o ID que possua o índice currentLength
            final newFetchResponse = await http.get(fetchUrl, headers: fetchHeaders);
            if (newFetchResponse.statusCode == 200) {
              var newFetchData = json.decode(newFetchResponse.body);
              String? newId;
              for (var data in newFetchData) {
                if (data['atributos']['indice'] == currentLength) {
                  newId = data['id'];
                  break;
                }
              }
              if (newId != null) {
                if (resp == '2') {
                  globalClearTasks = true;
                } else if (resp == '3') {
                  globalClearTasks = false;
                }
                globalTarefas = tarefas;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyHomePage(
                      title: 'Lista de Tarefas',
                      token: globalToken!,
                      email: globalEmail!,
                      id: newId!,
                    ),
                  ),
                );
              } else {
                print('Erro ao encontrar a nova lista de tarefas criada.');
              }
            } else {
              print('Erro ao buscar listas de tarefas: ${newFetchResponse.statusCode} - ${newFetchResponse.body}');
            }
        } else {
          print('Erro ao criar nova lista de tarefas: ${response.statusCode} - ${response.body}');
        }
      } catch (e) {
        print('Ocorreu um erro ao criar nova lista de tarefas: ${e.toString()}');
      }
    } else {
      print('Erro ao buscar listas de tarefas: ${fetchResponse.statusCode} - ${fetchResponse.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao buscar listas de tarefas: ${e.toString()}');
  }
}

void _showTaskDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Recebi uma lista de tarefas. O que você gostaria de fazer com ela? Escolha uma opção'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleTaskResponse('1');
                _dialogShown = false;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continuar o chat'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleTaskResponse('2');
                _dialogShown = false;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Criar a lista de tarefas apagando as tarefas anteriores'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _handleTaskResponse('3');
                _dialogShown = false;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Adicionar essas tarefas à lista de tarefas já existente'),
            ),
          ],
        ),
      );
    },
  );
}


  String formatTimestamp(String timestamp, String sender) {
    final year = timestamp.substring(0, 4);
    final month = timestamp.substring(5, 7);
    final day = timestamp.substring(8, 10);
    final time = timestamp.substring(11, 16);

    if (sender == 'assistente') {
      return 'Respondida às $time, do dia $day/$month/$year';
    } else {
      return 'Lida às $time, do dia $day/$month/$year';
    }
  }


  @override
  Widget build(BuildContext context) {
    // Verifica se hasTasks é verdadeiro e exibe o diálogo após um pequeno atraso
    if (hasTasks && !_dialogShown) {
      _dialogShown = true;
      Future.delayed(Duration.zero, () => _showTaskDialog());
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue[700],
              ),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.zero,
              child: Container(
                height: 30, // Ajuste a altura conforme necessário
                alignment: Alignment.center,
                child: const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Lista de lista de tarefas'),
              onTap: () {
                globalClearTasks = false;
                globalTarefas = [];
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/listadeLista');
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Lista de Chats'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/listadechats'); // Navegar para a tela de Lista de Chats
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_comment),
              title: const Text('Iniciar outra conversa'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NovaConversaScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController, // Adicione o ScrollController aqui
              padding: const EdgeInsets.all(8.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUserMessage = message.sender == 'usuario';
                return Align(
                  alignment: isUserMessage ? Alignment.centerRight : Alignment.centerLeft,
                  child: Callout(
                    triangleSize: 20,
                    triangleHeight: 10,
                    backgroundColor: isUserMessage ? Colors.blue : Colors.grey[300]!,
                    isLeft: !isUserMessage,
                    position: isUserMessage ? "right" : "left",
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.text,
                          style: TextStyle(
                            color: isUserMessage ? Colors.white : Colors.black,
                            fontSize: 20, // Aumentar o tamanho da fonte
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatTimestamp(message.timestamp, message.sender),
                          style: TextStyle(
                            color: message.sender == 'assistente' ? Colors.grey : Colors.white,
                            fontSize: 10, // Fonte bem pequena
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 20), // Aumentar o tamanho da fonte
              ),
            ),
          if (!hasTasks)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: 'Digite uma mensagem',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                        ),
                        style: const TextStyle(fontSize: 20), // Aumentar o tamanho da fonte
                        minLines: 1,
                        maxLines: 5, // Permite que o texto pule para a próxima linha
                        onSubmitted: isWaitingForResponse ? null : (_) => _sendMessage(), // Desabilitar enquanto espera resposta
                        enabled: !isWaitingForResponse, // Desabilitar enquanto espera resposta
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: isWaitingForResponse ? null : _sendMessage, // Desabilitar enquanto espera resposta
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class CalloutPainter extends CustomPainter {
  final double triangleSize;
  final double triangleHeight;
  final String position;
  final Color backgroundColor;
  final bool isLeft; // Define se o balão é da esquerda ou direita

  CalloutPainter({
    required this.triangleSize,
    required this.triangleHeight,
    required this.position,
    required this.backgroundColor,
    this.isLeft = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;

    final Path balloonPath = Path();

    // Definir o corpo do balão (retângulo arredondado)
    const double margin = 10;
    const double radius = 8;
    final double bodyHeight = size.height - triangleHeight - margin;

    balloonPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(margin, margin, size.width - 2 * margin, bodyHeight),
      const Radius.circular(radius),
    ));

    // Desenhar a seta na parte de baixo com inclinação para fora
    final Path trianglePath = Path();

    if (position == "left") {
      // Seta no lado esquerdo inferior, inclinada para a esquerda (obtusa)
      trianglePath.moveTo(
          margin + 10, bodyHeight + margin); // Base esquerda da seta
      trianglePath.lineTo(margin + 10 + triangleSize,
          bodyHeight + margin); // Base direita da seta
      trianglePath.lineTo(
          margin - 10, size.height); // Ponta da seta inclinada para fora
    } else if (position == "right") {
      // Seta no lado direito inferior, inclinada para a direita (obtusa)
      trianglePath.moveTo(size.width - margin - 10 - triangleSize,
          bodyHeight + margin); // Base esquerda da seta
      trianglePath.lineTo(size.width - margin - 10,
          bodyHeight + margin); // Base direita da seta
      trianglePath.lineTo(size.width + 10 - margin,
          size.height); // Ponta da seta inclinada para fora
    } else {
      // Seta no centro inferior (isósceles)
      double centerX = (size.width - triangleSize) / 2;
      trianglePath.moveTo(
          centerX, bodyHeight + margin); // Base esquerda da seta
      trianglePath.lineTo(
          centerX + triangleSize, bodyHeight + margin); // Base direita da seta
      trianglePath.lineTo(
          centerX + triangleSize / 2, size.height); // Ponta da seta (centro)
    }

    balloonPath.addPath(trianglePath, Offset.zero);

    // Desenhar o balão e a seta
    canvas.drawShadow(balloonPath, Colors.black, 6, false);
    canvas.drawPath(balloonPath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class Callout extends StatelessWidget {
  final Widget child;
  final double triangleSize;
  final double triangleHeight;
  final String position;
  final Color backgroundColor;
  final bool isLeft;

  const Callout({
    super.key,
    required this.child,
    this.triangleSize = 20,
    this.triangleHeight = 10,
    this.position = "left",
    this.backgroundColor = Colors.white,
    this.isLeft = true,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double maxWidth = constraints.maxWidth * 0.6; // Máximo de 60% da largura da tela
        double minWidth = 100.0; // Largura mínima do balão

        return CustomPaint(
          painter: CalloutPainter(
            triangleSize: triangleSize,
            triangleHeight: triangleHeight,
            position: position,
            backgroundColor: backgroundColor,
            isLeft: isLeft,
          ),
          child: Container(
            constraints: BoxConstraints(
              minWidth: minWidth,
              maxWidth: maxWidth,
            ),
            padding: const EdgeInsets.all(16.0),
            child: child,
          ),
        );
      },
    );
  }
}

class NovaConversaScreen extends StatefulWidget {
  const NovaConversaScreen({super.key});

  @override
  _NovaConversaScreenState createState() => _NovaConversaScreenState();
}

class _NovaConversaScreenState extends State<NovaConversaScreen> {
  @override
  void initState() {
    super.initState();
     novaConversa();
  }


  Future<void> novaConversa() async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/cria_conversa');
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $globalToken',
    };

    try {
      final response = await http.post(url, headers: headers);
      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData != null && responseData.isNotEmpty) {
          globalId = responseData;
        }
        // print('Conversa criada com sucesso!');
        if (mounted) {
          Navigator.pushReplacementNamed(
            context,
            '/chat',
            arguments: {'token': globalToken!, 'id': globalId!},
          );
        }
      } else if (response.statusCode == 401 && jsonDecode(response.body)['code'] == 'PGRST301') {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('O tempo de login expirou. Por favor, faça login novamente.')),
          );
        }
      } else {
        // print('Erro ao criar conversa: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      // print('Ocorreu um erro ao criar conversa: ${e.toString()}');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar outra conversa'),
      ),
      body: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
