import mongoose, { Schema, Document } from 'mongoose';

export interface IPost extends Document {
  author: mongoose.Types.ObjectId;
  text?: string;
  replyTo?: mongoose.Types.ObjectId;
  rootPost?: mongoose.Types.ObjectId;
  repostOf?: mongoose.Types.ObjectId;
  hashtags: string[];
  mentions: mongoose.Types.ObjectId[];
  attachments: {
    type: 'Image' | 'Video' | 'Audio' | 'Poll';
    url?: string;
    contentId?: mongoose.Types.ObjectId;
    aspectRatio?: number;
    pollOptions?: {
      id: string;
      text: string;
      voteCount: number;
    }[];
    pollQuestion?: string;
    pollTotalVotes?: number; // Interface'de eksikti, eklendi
    pollEndsAt?: Date;
  }[];
  associatedContent?: {
    refId: mongoose.Types.ObjectId;
    modelType: 'Item' | 'Book' | 'Vehicle';
  };
  visibility: 'public' | 'followers' | 'private';
  replyPolicy: 'everyone' | 'followers' | 'mentioned';
  isEdited: boolean;
  isDeleted: boolean;
  stats: {
    viewsCount: number;
    likesCount: number;
    dislikesCount: number;
    repliesCount: number;
    repostsCount: number;
    bookmarksCount: number;
    reportsCount: number;
    quotesCount?: number; // Service'de kullanılmış ama interface'de yoktu
  };
  metadata: {
    deviceInfo?: string;
    ipAddress?: string;
    isSensitive: boolean;
    lang?: string;
  };
  location?: {
    type: 'Point';
    coordinates: number[];
    name?: string;
  };
  createdAt: Date;
  updatedAt: Date;
  calculateEngagement(): number;
}

const PostSchema: Schema = new Schema({
  author: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
  text: { type: String, maxlength: 2200, trim: true },

  // --- RECURSIVE (Yorum) YAPISI ---
  replyTo: { type: Schema.Types.ObjectId, ref: 'Post', default: null, index: true, sparse: true },
  rootPost: { type: Schema.Types.ObjectId, ref: 'Post', default: null, index: true, sparse: true },
  repostOf: { type: Schema.Types.ObjectId, ref: 'Post', default: null, index: true, sparse: true },

  hashtags: [{ type: String, lowercase: true, index: true }],
  mentions: [{ type: Schema.Types.ObjectId, ref: 'User' }],

  attachments: [{
    type: { type: String, enum: ['Image', 'Video', 'Audio', 'Poll'], required: true },
    url: {
      type: String,
      required: function (this: any) { return this.type !== 'Poll'; }
    },
    contentId: Schema.Types.ObjectId,
    aspectRatio: Number,
    pollQuestion: { type: String, maxlength: 300 },
    pollOptions: [{
      _id: false,
      id: String,
      text: { type: String, required: true, maxlength: 50 }, // 20 karakter az olabilir, 50 yaptım
      voteCount: { type: Number, default: 0, min: 0 }
    }],
    pollTotalVotes: { type: Number, default: 0 },
    pollEndsAt: Date
  }],

  associatedContent: {
    _id: false,
    refId: { type: Schema.Types.ObjectId, refPath: 'associatedContent.modelType' },
    modelType: { type: String, enum: ['Item', 'Book', 'Vehicle'] }
  },

  visibility: { type: String, enum: ['public', 'followers', 'private'], default: 'public' },
  replyPolicy: { type: String, enum: ['everyone', 'followers', 'mentioned'], default: 'everyone' },

  isEdited: { type: Boolean, default: false },
  isDeleted: { type: Boolean, default: false, index: true },

  stats: {
    viewsCount: { type: Number, default: 0, min: 0 },
    likesCount: { type: Number, default: 0, min: 0 },
    dislikesCount: { type: Number, default: 0, min: 0 },
    repliesCount: { type: Number, default: 0, min: 0 },
    repostsCount: { type: Number, default: 0, min: 0 },
    bookmarksCount: { type: Number, default: 0, min: 0 },
    reportsCount: { type: Number, default: 0, min: 0 },
    quotesCount: { type: Number, default: 0, min: 0 }
  },

  metadata: {
    deviceInfo: String,
    ipAddress: String,
    isSensitive: { type: Boolean, default: false },
    lang: String
  },

  location: {
    type: { type: String, enum: ['Point'], default: 'Point' },
    coordinates: { type: [Number], index: '2dsphere' },
    name: String
  }
}, { timestamps: true });

// Indexler
PostSchema.index({ text: 'text', hashtags: 'text' }, { weights: { hashtags: 10, text: 5 } });
PostSchema.index({ author: 1, isDeleted: 1, visibility: 1, createdAt: -1 });
PostSchema.index({ 'stats.likesCount': -1, 'stats.viewsCount': -1, createdAt: -1 });
PostSchema.index({ rootPost: 1, isDeleted: 1, createdAt: 1 });
PostSchema.index({ replyTo: 1, isDeleted: 1, visibility: 1, createdAt: -1 });
PostSchema.index({ repostOf: 1, author: 1, isDeleted: 1 });
PostSchema.index({ hashtags: 1, createdAt: -1, visibility: 1 });

// Methods
PostSchema.methods.toJSON = function () {
  const obj = this.toObject();
  if (obj.metadata) delete obj.metadata.ipAddress;
  return obj;
};

PostSchema.methods.calculateEngagement = function (): number {
  const { viewsCount, likesCount, repliesCount, repostsCount } = this.stats;
  if (!viewsCount || viewsCount === 0) return 0;
  const engagement = likesCount + repliesCount + repostsCount;
  return (engagement / viewsCount) * 100;
};

// Hooks
PostSchema.pre('save', async function (next) {
  const post = this as unknown as IPost;
  if (post.isModified('text') && post.text) {
    const extractedTags = post.text.match(/#[\p{L}\p{N}_]+/gu);
    post.hashtags = extractedTags
      ? extractedTags.map(tag => tag.slice(1).toLowerCase())
      : [];
  }
});

PostSchema.post('save', async function (doc: any) {
  if (doc.isDeleted && doc.replyTo) {
    await mongoose.model('Post').updateOne(
      { _id: doc.replyTo },
      { $inc: { 'stats.repliesCount': -1 } }
    );
  }
});

export default mongoose.model<IPost>('Post', PostSchema);