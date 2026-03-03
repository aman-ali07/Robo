<?php
/**
 * RoboAlchmist theme functions and definitions
 */

function electromaker_setup()
{
    // Add default posts and comments RSS feed links to head.
    add_theme_support('automatic-feed-links');

    // Let WordPress manage the document title.
    add_theme_support('title-tag');

    // Enable support for Post Thumbnails on posts and pages.
    add_theme_support('post-thumbnails');

    // This theme uses wp_nav_menu() in one location.
    register_nav_menus(array(
        'menu-1' => esc_html__('Primary', 'electromaker'),
    ));

    // Add support for core custom logo.
    add_theme_support('custom-logo', array(
        'height' => 250,
        'width' => 250,
        'flex-width' => true,
        'flex-height' => true,
    ));

    // WooCommerce Support
    add_theme_support('woocommerce');
    add_theme_support('wc-product-gallery-zoom');
    add_theme_support('wc-product-gallery-lightbox');
    add_theme_support('wc-product-gallery-slider');
}
add_action('after_setup_theme', 'electromaker_setup');

function electromaker_scripts()
{
    wp_enqueue_style('electromaker-style', get_stylesheet_uri());
}
add_action('wp_enqueue_scripts', 'electromaker_scripts');

/**
 * Handle Inquiry Form Submission
 */
function electromaker_handle_inquiry()
{
    if (!isset($_POST['inquiry_nonce']) || !wp_verify_nonce($_POST['inquiry_nonce'], 'electromaker_inquiry_nonce')) {
        wp_die('Security check failed.');
    }

    $name = sanitize_text_field($_POST['inq_name'] ?? '');
    $email = sanitize_email($_POST['inq_email'] ?? '');
    $phone = sanitize_text_field($_POST['inq_phone'] ?? '');
    $message = sanitize_textarea_field($_POST['inq_message'] ?? '');

    if (empty($name) || empty($email) || empty($message)) {
        wp_redirect(add_query_arg('inquiry', 'error', wp_get_referer()));
        exit;
    }

    $to = get_option('admin_email');
    $subject = "New Inquiry from $name - RoboAlchmist";
    $body = "Name: $name\nEmail: $email\nPhone: $phone\n\nMessage:\n$message";
    $headers = array('Content-Type: text/plain; charset=UTF-8', "Reply-To: $email");

    wp_mail($to, $subject, $body, $headers);

    wp_redirect(add_query_arg('inquiry', 'sent', wp_get_referer()));
    exit;
}
add_action('admin_post_nopriv_electromaker_inquiry', 'electromaker_handle_inquiry');
add_action('admin_post_electromaker_inquiry', 'electromaker_handle_inquiry');

