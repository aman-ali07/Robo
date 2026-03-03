<footer id="colophon" class="site-footer">
    <div class="container">
        <div class="site-info">
            <a href="<?php echo esc_url(__('https://wordpress.org/', 'electromaker')); ?>">
                <?php
                /* translators: %s: CMS Name, i.e. WordPress. */
                printf(esc_html__('Proudly powered by %s', 'electromaker'), 'WordPress');
                ?>
            </a>
            <span class="sep"> | </span>
            <?php
            /* translators: 1: Theme name, 2: Theme author. */
            printf(esc_html__('Theme: %1$s by %2$s.', 'roboalchmist'), 'RoboAlchmist', 'Antigravity');
            ?>
        </div><!-- .site-info -->

        <div class="footer-widgets">
            <p>&copy; <?php echo date('Y'); ?> RoboAlchmist Store. All rights reserved.</p>
        </div>
    </div>
</footer><!-- #colophon -->
</div><!-- #page -->

<?php wp_footer(); ?>

</body>

</html>