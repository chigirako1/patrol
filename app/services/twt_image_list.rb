# coding: utf-8

# =============================================================================
# 
# =============================================================================
class TwtImage
    attr_accessor :tweet_id, :pic_no, :file_path, :base64str, :download_datetime

    def initialize(tweet_id, pic_no, file_path, base64str, download_datetime)
        @tweet_id = tweet_id
        @pic_no = pic_no
        @file_path = file_path
        @base64str = base64str
        @download_datetime = download_datetime
    end

    def <=>(other)
        return nil unless other.is_a?(TwtImage)
        [tweet_id, pic_no, file_path] <=> [other.tweet_id, other.pic_no, other.file_path]
    end

    def datetime
        Twt::get_timestamp(self.tweet_id)
    end

    def file_path_str
        Twt::twt_path_str self.file_path
    end

    def first_pic?
        self.pic_no == 0
    end

    def self.tweet_image_to_hash(tweet_images)
        hash = Hash.new {|h, k| h[k] = []}

        tweet_images.each do |x|
            hash[x.tweet_id] << x
        end

        hash
    end
end

# =============================================================================
# 
# =============================================================================
class TwtPost
    attr_accessor :tweet_id, :datetime, :twt_image_list

    def initialize(tweet_id)
        @tweet_id = tweet_id
        @twt_image_list = []
    end
end

# =============================================================================
# 
# =============================================================================
class TwtImageList
    attr_accessor :list

    def initialize(img_path_list, new2old=false)
        @list = []

        img_path_list.each do |fpath|
            #tweet_id, pic_no = TweetInfo::get_tweet_info_from_filepath(fpath)
            tweet_id, pic_no, media_id, base64str = TweetInfo::get_tweet_info_ex(File.basename fpath)
            if tweet_id == 0
                tweet_id = media_id if media_id
            end
            download_datetime = nil
            @list << TwtImage.new(tweet_id, pic_no, fpath, base64str, download_datetime)
        end
        @list.sort_by! {|x| [x.tweet_id, -x.pic_no, x.file_path]}
        @list.reverse! if new2old
    end

    def search_tweet(tweet_id)
        lists = []
        list.each do |timg|
            if timg.tweet_id == tweet_id
                lists << timg
            end
        end
        lists
    end

    def calc_freq
        # 新しい順になっている必要がある
        freq = (Twt::calc_freq(@list.map {|x| x.file_path})).to_f
    end

    def latest_tweet_id()
        twtimg = list.first
        STDERR.puts %!# latest_tweet_id=#{twtimg.tweet_id} path="#{twtimg.file_path}"### #{TweetInfo::get_tweet_info_from_filepath(twtimg.file_path)}!
        twtimg.tweet_id
    end

    def sub_list_by_date(target_date)
        hash = TwtImageList.group_by(@list)
        TwtImageList.filter_hash_by_date_range(hash, target_date)
    end

    def self.search_pinned_tweet_img_path(twt_pic_path_list, pinned_tweet_id)
        twt_img_list = TwtImageList.new(twt_pic_path_list, true)
        tweets = twt_img_list.search_tweet(pinned_tweet_id)
        tweets.map {|x| x.file_path}
    end

    def self.filter_hash_by_date_range(hash, target_date)
        result = {}

        # 3. 指定された日付より後のキーから最小のもの（直近の未来）を特定して追加
        next_key = hash.keys.select { |date| date > target_date }.min
        result[next_key] = hash[next_key] if next_key

        # 1. 指定された日付と完全に一致するキーが存在するかチェック
        if hash.key?(target_date)
            result[target_date] = hash[target_date]
        end

        # 2. 指定された日付より前のキーから最大のもの（直近の過去）を特定して追加
        prev_key = hash.keys.select { |date| date < target_date }.max
        result[prev_key] = hash[prev_key] if prev_key

        result
    end

    #beginning_of_month/to_date
    def self.group_by(list, key_method = :to_date)
        hash = Hash.new { |h, k| h[k] = [] }

        list.each do |twt_img|
            if twt_img.tweet_id == 0
                # TODO:???
                #next
                ts = Util::mtime twt_img.file_path
            else
                ts = twt_img.datetime
            end
            hash[ts.public_send(key_method)] << twt_img
        end

        hash
    end

    def self.stat(date_group)
    end

    def self.a_to_h(data)
        result = data.each_with_object(Hash.new { |h, k| h[k] = [] }) do |(key, value), hash|
            hash[key] << value
        end

        result
=begin
        #data = [[1, "a"], [1, "b"], [2, "c"]]

        # group_by で 1段目の要素（キー）ごとにまとめる
        grouped = data.group_by(&:first)

        # 値（ペアの配列）から、2番目の要素だけを抽出する
        result = grouped.transform_values { |pairs| pairs.map(&:last) }
=end
    end
end

# =============================================================================
# 
# =============================================================================
class TwtImageGroup
end

