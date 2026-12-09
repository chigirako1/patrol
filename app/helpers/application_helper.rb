
module ApplicationHelper
    BASE_TITLE = "巡回app".freeze
    
    DM_AI_ICON = "🤖"
    DM_HAND_ICON ="✍️"
    R18_ICON = "🔞"
    R15_ICON = "💋"
    R12_ICON = "☺️"
    PXV_ICON = "🅿️"
    TWT_ICON = "🆃" #X
    PRIVATE_ICON = "🔒️"
    SEARCH_EMOJI = "🔍️"

    EMJ_SP = "📲"

    def full_title(page_title)
        if page_title.blank?
            BASE_TITLE
        else
            "#{page_title} - #{BASE_TITLE}"
        end
    end

    def link_to_ex(txt, link, newtab=true)
        if newtab
            link_to(txt, link, target: :_blank, rel: "noopener noreferrer")
        else
            link_to(txt, link)
        end
    end

    def image_link(filepath, class_str = "fixed-height-img")
        link_to_ex(image_tag(filepath, class: class_str), filepath)
        #, :alt => path
    end

    def get_image_class(std)
        if std
            "fixed-height-img"
        else
            "fixed-height-mini-img"
        end
    end

    def get_val(orig_val, target_symbol)
        if orig_val.presence
            val = orig_val
        elsif params[target_symbol].presence
            val = params[target_symbol]
        else
            val = ""
        end
        val
    end

    def td_date_bg_color(dayn)
        if dayn < 7
            #bgcolor = "palegreen"
            bgcolor = "grey"
        elsif dayn > 365 * 2
            bgcolor = "darkred"
        elsif dayn > 365
            bgcolor = "red"
        elsif dayn > 180
            bgcolor = "yellow"
        elsif dayn > 90
            bgcolor = "khaki"
        elsif dayn > 30
            bgcolor = "palegreen"
        else
            bgcolor = "beige"
        end
        bgcolor
    end

    def yellow_shade(value)
        # 100以上なら完全な黄色
        return "#FFFF00" if value >= 100
        
        # 15以下ならごく薄い黄色
        #return "#111100" if value <= 15

        base = 204#255#204
        min = 10
        max = 100

        # 15〜99 の間で B（青）の値を線形補間
        blue_intensity = ((value - min) * (0 - base) / (max - min) + base).to_i
        blue_hex = blue_intensity.to_s(16).rjust(2, '0').upcase
        #STDERR.puts %!#{value}=>"#{blue_intensity}(##{blue_hex})"!
         "#FFFF#{blue_hex}"
    end

    def pred_bg_color(pred)
        if pred < 1
            bgcolor = "grey"
        elsif pred > 10
            #bgcolor = "khaki"
            bgcolor = yellow_shade(pred)
        else
            bgcolor = "beige"
        end
        bgcolor
    end

    def percent_star(percent)
        n10 = percent / 10
        n2 = (percent - (n10 * 10)) / 2
        %!#{"★" * n10}#{"*" * n2}!
    end

    def smart_date(date)
        return "" if date.blank?
    
        if date.year == Date.current.year
            if date.today?
                "今日(#{date.strftime("%-m月%-d日")})"
            else
                date.strftime("%-m月%-d日")
            end
        else
            date.strftime("%Y年%-m月%-d日")
        end
    end

    def format_timestamp(time, zone: Time.zone)
        return nil if time.blank?

        localized_time = time.in_time_zone(zone)
        current_year = zone.now.year

        if localized_time.year == current_year
            localized_time.strftime("%m/%d %H:%M:%S")
        else
            localized_time.strftime("%Y/%m/%d %H:%M:%S")
        end
    end

    def format_seconds(seconds)
        #duration = seconds.to_i.seconds
        #parts = duration.parts
        parts = ActiveSupport::Duration.build(seconds).parts

        #STDERR.puts %!#{parts}!

        days    = parts[:days].to_i + parts[:weeks].to_i * 7
        hours   = parts[:hours].to_i
        minutes = parts[:minutes].to_i
        secs    = parts[:seconds].to_i

        #p duration
        #p parts

        result = []
        result << "#{days}日" if days > 0
        result << "#{hours}時間" if hours > 0 || days > 0
        result << "#{minutes}分" if minutes > 0 || hours > 0 || days > 0
        result << "#{secs}秒"

        result.join
    end

    def format_seconds2(seconds)
        hours   = seconds / 3600
        minutes = (seconds % 3600) / 60
        secs    = seconds % 60

        # ゼロ埋め表示（00:00:00）にしたい場合
        format("%02d:%02d:%02d", hours, minutes, secs)
    end
end
