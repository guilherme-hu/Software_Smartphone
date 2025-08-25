import 'dart:convert';
import 'package:http/http.dart' as http;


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

  Future<void> alterar(String email, String token, String id, String novoTitulo) async {
    final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2', {'id': 'eq.$id'});
    final headers = {
      'accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    final body = json.encode({
      'email': email,
      'valor': [],
      'atributos': {'titulo': "novoTitulo", 'indice': 0},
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

Future<void> novaTarefa(String email, String token) async {
  final url = Uri.https('barra.cos.ufrj.br:443', '/rest/tarefasv2');
  final headers = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
  final body = json.encode({
    'email': email,
    'valor': ["oi", "tchau"],
    'atributos': "Bait",
  });

  try {
    final response = await http.post(url, headers: headers, body: body);
    if (response.statusCode == 201) {
      print('Tarefas criadas com sucesso');
    } else {
      print('Erro ao criar tarefas: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao criar tarefas: ${e.toString()}');
  }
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
      print("Tarefas: ${responseData}");
    } else {
      print('Erro ao buscar tarefas: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao buscar tarefas: ${e.toString()}');
  }
}

Future<void> fazerLogin(String email, String senha) async {
  final url = Uri.https('barra.cos.ufrj.br:443', '/rest/rpc/fazer_login');
  final headers = {
    'accept': 'application/json',
    'Content-Type': 'application/json',
  };
  final Map<String, String> body = {
    'email': email,
    'senha': senha,
  };
  final String jsonBody = json.encode(body);

  try {
    final response = await http.post(url, headers: headers, body: jsonBody);
    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);
      String token = responseData['token'];
//       print('Login realizado com sucesso: $token');
      // await apagar(email, token);  // Primeiro apaga as tarefas
      await novaTarefa(email, token);  // Depois cria novas tarefas
      // await alterar(email,token);
      // await fetch(email, token);  // Finalmente, busca as tarefas
//       print(token);
    } else {
      print('Erro ao fazer login: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Ocorreu um erro ao fazer login: ${e.toString()}');
  }
}

void main() {
  fazerLogin('bait2@gmail.com', 'sorria123');
}
