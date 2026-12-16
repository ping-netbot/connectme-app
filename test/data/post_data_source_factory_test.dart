import 'package:connectme_app/data/datasources/local_post_datasource.dart';
import 'package:connectme_app/data/datasources/post_data_source_factory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('with no Firebase project the factory hands out the local source', () {
    final PostDataSourceFactory factory = const PostDataSourceFactory();
    expect(factory.create(), isA<LocalPostDataSource>());
    expect(factory.create().sourceLabel, 'local cache');
  });
}
