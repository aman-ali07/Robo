<?php
/**
 * The template for displaying WooCommerce pages
 */

get_header();
?>

<main id="primary" class="site-main container" style="padding: 40px 20px;">
    <?php woocommerce_content(); ?>
</main>

<?php
get_footer();
