/// [fresh] waits for an answer, [working] is being answered, [draft] has an
/// answer nobody sent yet, [closed] needs none.
enum CommentStatus { fresh, working, draft, replied, closed }

enum CommentFilter { waiting, answered, all }

class PostComment {
  const PostComment({
    required this.id,
    required this.channelId,
    required this.body,
    required this.at,
    required this.status,
    this.author,
    this.hidden = false,
    this.reply,
    this.byAi = false,
    this.repliedAt,
    this.note,
    this.postCaption,
    this.postPicture,
    this.postLink,
  });

  final String id;
  final String channelId;
  final String? author;

  /// Empty for a picture or a sticker.
  final String body;
  final DateTime at;
  final CommentStatus status;
  final bool hidden;

  /// The answer under the comment, or the draft of one.
  final String? reply;
  final bool byAi;
  final DateTime? repliedAt;

  /// Why a draft waits: a code, or a sentence.
  final String? note;
  final String? postCaption;
  final String? postPicture;
  final String? postLink;

  bool get waits => status == CommentStatus.fresh || status == CommentStatus.draft;
  bool get canAnswer => waits || status == CommentStatus.closed;
  String? get draft => status == CommentStatus.draft ? reply : null;

  /// The answers of the server name no post, so it is kept from before.
  PostComment withPostOf(PostComment old) => PostComment(
        id: id,
        channelId: channelId,
        body: body,
        at: at,
        status: status,
        author: author,
        hidden: hidden,
        reply: reply,
        byAi: byAi,
        repliedAt: repliedAt,
        note: note,
        postCaption: old.postCaption,
        postPicture: old.postPicture,
        postLink: old.postLink,
      );
}

/// Which comments: of every page, or of one post.
typedef CommentQuery = ({CommentFilter filter, String? postId, String? channelId});
typedef CommentPage = ({List<PostComment> comments, int waiting, bool more});
