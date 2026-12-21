<?php
/**
 * パンくずリスト生成
 *
 * 使用方法: テンプレート内で <?php breadcrumb(); ?> を呼び出す
 * 構造化データ（Schema.org BreadcrumbList）対応
 *
 * @package MyTheme
 */

function breadcrumb() {
    global $post;

    if (is_front_page() || is_admin()) {
        return;
    }

    // 現在のページより上の階層（name と url はエスケープせずに入れ、出力時にまとめてエスケープする）
    $items = array(
        array('name' => 'ホーム', 'url' => home_url()), // TOPページ（必ず表示）
    );
    $title = '';

    if (is_category()) {
        // カテゴリーアーカイブ（親カテゴリーの階層を表示）
        $cat = get_queried_object();
        if ($cat->parent != 0) {
            foreach (array_reverse(get_ancestors($cat->cat_ID, 'category')) as $ancestor) {
                $items[] = array('name' => get_cat_name($ancestor), 'url' => get_category_link($ancestor));
            }
        }
        $title = single_cat_title('', false);

    } elseif (is_tag()) {
        $title = '「' . single_tag_title('', false) . '」一覧';

    } elseif (is_date()) {
        $title = get_the_time('Y年n月');

    } elseif (is_author()) {
        $title = get_the_author_meta('last_name') . ' ' . get_the_author_meta('first_name') . 'の記事一覧';

    } elseif (is_page()) {
        // 固定ページ（親ページの階層を表示）
        if ($post->post_parent != 0) {
            foreach (array_reverse(get_post_ancestors($post->ID)) as $ancestor) {
                $items[] = array('name' => get_the_title($ancestor), 'url' => get_permalink($ancestor));
            }
        }
        $title = get_the_title();

    } elseif (is_singular()) {
        // 投稿・カスタム投稿詳細（投稿タイプのアーカイブリンクを挿入）
        $post_type = get_post_type();
        $post_type_object = get_post_type_object($post_type);
        if ($post_type_object) {
            $archive_link = get_post_type_archive_link($post_type);
            // postタイプ等でhas_archiveが無効の場合、同名スラッグの固定ページにフォールバック
            if (!$archive_link) {
                $archive_page = get_page_by_path($post_type === 'post' ? 'news' : $post_type);
                if ($archive_page) {
                    $archive_link = get_permalink($archive_page);
                }
            }
            if ($archive_link) {
                $items[] = array('name' => $post_type_object->labels->name, 'url' => $archive_link);
            }
        }
        $title = get_the_title();

    } elseif (is_tax()) {
        // カスタムタクソノミーアーカイブ
        $query = get_queried_object();
        $post_type_object = get_post_type_object(get_post_type());
        if ($post_type_object) {
            $archive_link = get_post_type_archive_link($post_type_object->name);
            if ($archive_link) {
                $items[] = array('name' => $post_type_object->labels->name, 'url' => $archive_link);
            }
        }

        // 親タームの階層を表示
        if ($query->parent != 0) {
            foreach (array_reverse(get_ancestors($query->term_id, $query->taxonomy)) as $ancestor) {
                $items[] = array('name' => get_term($ancestor, $query->taxonomy)->name, 'url' => get_term_link($ancestor, $query->taxonomy));
            }
        }
        $title = $query->name;

    } elseif (is_post_type_archive()) {
        $title = post_type_archive_title('', false);

    } elseif (is_404()) {
        $title = 'ページが見つかりません';

    } elseif (is_search()) {
        $title = get_search_query() . 'の検索結果';
    }

    echo '<nav id="breadcrumbs" aria-label="パンくずリスト">';
    echo '<ol class="c_bread" itemscope itemtype="https://schema.org/BreadcrumbList">';

    foreach ($items as $index => $item) {
        echo '<li itemscope class="c_bread_item" itemprop="itemListElement" itemtype="https://schema.org/ListItem">';
        echo '<a itemprop="item" href="' . esc_url($item['url']) . '"><span itemprop="name">' . esc_html($item['name']) . '</span></a>';
        echo '<meta itemprop="position" content="' . (int) ($index + 1) . '" /></li>';
    }

    // 現在のページ（リンクなし）
    echo '<li class="c_bread_item" itemprop="itemListElement" itemscope itemtype="https://schema.org/ListItem">';
    echo '<span itemprop="name">' . esc_html($title) . '</span>';
    echo '<meta itemprop="position" content="' . (int) (count($items) + 1) . '"></li>';
    echo '</ol></nav>';
}
