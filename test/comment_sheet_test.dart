import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissan/features/community/models/community_comment.dart';
import 'package:kissan/features/community/models/community_post_model.dart';
import 'package:kissan/features/community/widgets/community_post_card.dart';

CommunityComment _comment(String id, String content, DateTime createdAt) {
  return CommunityComment(
    id: id,
    postId: 'post-1',
    userId: 'user-1',
    userName: 'Farmer $id',
    content: content,
    createdAt: createdAt,
  );
}

CommunityPost _post() {
  return CommunityPost(
    id: 'post-1',
    authorId: 'author-1',
    authorName: 'Author',
    title: 'Post title',
    content: 'Post content',
    createdAt: DateTime.utc(2026, 1, 1),
    likeCount: 0,
    commentCount: 2,
  );
}

class _CountingStream extends Stream<List<CommunityComment>> {
  _CountingStream(this._inner, this._onSubscribe);

  final Stream<List<CommunityComment>> _inner;
  final void Function() _onSubscribe;

  @override
  StreamSubscription<List<CommunityComment>> listen(
    void Function(List<CommunityComment>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    _onSubscribe();
    return _inner.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

class _Harness extends StatefulWidget {
  final Widget child;

  const _Harness({super.key, required this.child});

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  EdgeInsets _insets = EdgeInsets.zero;

  void openKeyboard() {
    setState(() => _insets = const EdgeInsets.only(bottom: 20));
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQueryData(size: const Size(800, 600), viewInsets: _insets),
      child: widget.child,
    );
  }
}

void main() {
  testWidgets(
    'comment sheet keeps comments across rebuilds and subscribes once',
    (tester) async {
      final controller = StreamController<List<CommunityComment>>();
      addTearDown(controller.close);

      var subscriptions = 0;
      final commentsStream = _CountingStream(
        controller.stream,
        () => subscriptions++,
      );

      final harnessKey = GlobalKey<_HarnessState>();
      await tester.pumpWidget(
        _Harness(
          key: harnessKey,
          child: MaterialApp(
            home: Scaffold(
              body: CommunityPostCard(
                post: _post(),
                commentsStream: commentsStream,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Comment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Before the first snapshot: loading, not the empty state.
      expect(find.text('No comments yet'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      controller.add([
        _comment('c1', 'First comment', DateTime.utc(2026, 1, 2)),
        _comment('c2', 'Second comment', DateTime.utc(2026, 1, 3)),
      ]);
      await tester.pump();
      expect(find.text('First comment'), findsOneWidget);
      expect(find.text('Second comment'), findsOneWidget);

      // Rebuild the sheet the way the keyboard opening / avatar load does.
      // The comment stream must not be resubscribed.
      harnessKey.currentState!.openKeyboard();
      await tester.pump();
      expect(find.text('First comment'), findsOneWidget);
      expect(find.text('Second comment'), findsOneWidget);
      expect(subscriptions, 1, reason: 'comment stream should be subscribed once');

      // A realtime update (e.g. a comment added by someone else) arrives.
      controller.add([
        _comment('c1', 'First comment', DateTime.utc(2026, 1, 2)),
        _comment('c2', 'Second comment', DateTime.utc(2026, 1, 3)),
        _comment('c3', 'Third comment', DateTime.utc(2026, 1, 4)),
      ]);
      await tester.pump();
      expect(find.text('Third comment'), findsOneWidget);
      expect(find.text('First comment'), findsOneWidget);
      expect(find.text('Second comment'), findsOneWidget);
    },
  );

  testWidgets('comment sheet shows a loading indicator before data', (tester) async {
    final controller = StreamController<List<CommunityComment>>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityPostCard(
            post: _post(),
            commentsStream: controller.stream,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Comment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No comments yet'), findsNothing);
  });

  testWidgets('comment sheet shows an error instead of an empty list', (
    tester,
  ) async {
    final errorStream = Stream<List<CommunityComment>>.error(
      Exception('boom'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityPostCard(
            post: _post(),
            commentsStream: errorStream,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Comment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Could not load comments.'), findsOneWidget);
    expect(find.text('No comments yet'), findsNothing);
  });

  testWidgets('comment sheet shows the empty state only for genuinely empty data', (
    tester,
  ) async {
    final emptyStream = Stream<List<CommunityComment>>.multi(
      (c) {
        c.add(const <CommunityComment>[]);
        c.close();
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityPostCard(
            post: _post(),
            commentsStream: emptyStream,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Comment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('No comments yet'), findsOneWidget);
  });
}
