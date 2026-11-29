import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/project.dart';

void main() {
  test('Project.fromJson maps snake_case keys from the API', () {
    final project = Project.fromJson({
      'id': 'abc',
      'title': 'Portfolio',
      'description': 'My website',
      'tech_stack': 'Django',
      'project_url': 'https://example.com/',
    });

    expect(project.id, 'abc');
    expect(project.techStack, 'Django');
    expect(project.projectImageUrl, '');
  });

  test('Project.toJson omits id and uses snake_case keys', () {
    const project = Project(
      id: 'abc',
      title: 'Portfolio',
      description: 'My website',
      techStack: 'Django',
      projectUrl: 'https://example.com/',
    );

    final json = project.toJson();
    expect(json.containsKey('id'), isFalse);
    expect(json['tech_stack'], 'Django');
  });
}
