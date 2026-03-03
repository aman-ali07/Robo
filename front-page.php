<?php
/**
 * The template for displaying the front page
 */

get_header();
?>

<div class="front-page-content">

    <!-- ===== HERO SLIDER ===== -->
    <section class="hero-slider-section">
        <div class="hero-slider" id="heroSlider">

            <div class="slide active" style="background: linear-gradient(135deg, #0d0d0d 60%, #151515 100%);">
                <div class="slide-inner">
                    <span class="slide-tag">Pro Series</span>
                    <h2>Cinematic Drones</h2>
                    <p>High-performance gimbals, advanced sensors & flight controllers for the ultimate aerial experience.</p>
                    <a href="<?php echo esc_url(get_permalink(wc_get_page_id('shop'))); ?>" class="slide-btn">Shop
                        Now</a>
                </div>
            </div>

            <div class="slide" style="background: linear-gradient(135deg, #0a0a0a 60%, #111111 100%);">
                <div class="slide-inner">
                    <span class="slide-tag">Enterprise</span>
                    <h2>Industrial Solutions</h2>
                    <p>Robust aerial platforms with thermal imaging for specialized operations.</p>
                    <a href="<?php echo esc_url(get_permalink(wc_get_page_id('shop'))); ?>" class="slide-btn">Explore
                        More</a>
                </div>
            </div>

            <div class="slide" style="background: linear-gradient(135deg, #050505 50%, #1a1a1a 100%);">
                <div class="slide-inner">
                    <span class="slide-tag">Accessories</span>
                    <h2>Intelligent Batteries</h2>
                    <p>Maximize flight time with our advanced power management systems.</p>
                    <a href="<?php echo esc_url(get_permalink(wc_get_page_id('shop'))); ?>" class="slide-btn">Get
                        Yours</a>
                </div>
            </div>

            <!-- Arrows -->
            <button class="slider-arrow left" onclick="moveSlide(-1)">&#10094;</button>
            <button class="slider-arrow right" onclick="moveSlide(1)">&#10095;</button>

            <!-- Dots -->
            <div class="slider-dots">
                <span class="dot active" onclick="goToSlide(0)"></span>
                <span class="dot" onclick="goToSlide(1)"></span>
                <span class="dot" onclick="goToSlide(2)"></span>
            </div>
        </div>
    </section>

    <!-- ===== CATEGORIES SECTION ===== -->
    <section class="categories-section">
        <div class="container">
            <h2 class="section-title">Shop by Category</h2>
            <p class="section-sub">Explore our 4 main categories of products</p>

            <div class="category-grid">

                <a href="<?php echo esc_url(get_term_link('drones', 'product_cat')); ?>" class="category-card">
                    <div class="cat-img-wrap">
                        <?php
                        $cat = get_term_by('slug', 'drones', 'product_cat');
                        if ($cat) {
                            $thumb_id = get_term_meta($cat->term_id, 'thumbnail_id', true);
                            $thumb = wp_get_attachment_url($thumb_id);
                        }
                        if (!empty($thumb)) {
                            echo '<img src="' . esc_url($thumb) . '" alt="Drone Parts">';
                        } else { ?>
                            <div class="cat-icon">🚁</div>
                        <?php } ?>
                    </div>
                    <h3>Drone Parts</h3>
                </a>

                <a href="<?php echo esc_url(get_term_link('iot-modules', 'product_cat')); ?>" class="category-card">
                    <div class="cat-img-wrap">
                        <?php
                        $cat2 = get_term_by('slug', 'iot-modules', 'product_cat');
                        if ($cat2) {
                            $thumb_id2 = get_term_meta($cat2->term_id, 'thumbnail_id', true);
                            $thumb2 = wp_get_attachment_url($thumb_id2);
                        }
                        if (!empty($thumb2)) {
                            echo '<img src="' . esc_url($thumb2) . '" alt="IoT Modules">';
                        } else { ?>
                            <div class="cat-icon">📡</div>
                        <?php } ?>
                    </div>
                    <h3>IoT and Wireless Modules</h3>
                </a>

                <a href="<?php echo esc_url(get_term_link('electronic-modules', 'product_cat')); ?>"
                    class="category-card">
                    <div class="cat-img-wrap">
                        <?php
                        $cat3 = get_term_by('slug', 'electronic-modules', 'product_cat');
                        if ($cat3) {
                            $thumb_id3 = get_term_meta($cat3->term_id, 'thumbnail_id', true);
                            $thumb3 = wp_get_attachment_url($thumb_id3);
                        }
                        if (!empty($thumb3)) {
                            echo '<img src="' . esc_url($thumb3) . '" alt="Electronic Modules">';
                        } else { ?>
                            <div class="cat-icon">🖥️</div>
                        <?php } ?>
                    </div>
                    <h3>Electronic Modules and Displays</h3>
                </a>

                <a href="<?php echo esc_url(get_term_link('maker-kits', 'product_cat')); ?>" class="category-card">
                    <div class="cat-img-wrap">
                        <?php
                        $cat4 = get_term_by('slug', 'maker-kits', 'product_cat');
                        if ($cat4) {
                            $thumb_id4 = get_term_meta($cat4->term_id, 'thumbnail_id', true);
                            $thumb4 = wp_get_attachment_url($thumb_id4);
                        }
                        if (!empty($thumb4)) {
                            echo '<img src="' . esc_url($thumb4) . '" alt="DIY Kits">';
                        } else { ?>
                            <div class="cat-icon">🔧</div>
                        <?php } ?>
                    </div>
                    <h3>DIY &amp; Maker Kits</h3>
                </a>

            </div>
        </div>
    </section>

    <!-- ===== FEATURED PRODUCTS ===== -->
    <section class="featured-products-section">
        <div class="container">
            <h2 class="section-title">Featured Products</h2>
            <p class="section-sub">Our 9 best-selling products, handpicked for you</p>

            <?php
            if (class_exists('WooCommerce')) {
                echo do_shortcode('[products limit="9" columns="3" orderby="popularity"]');
            } else {
                echo '<p style="text-align:center; color:#ccc;">Please install WooCommerce to see products.</p>';
            }
            ?>

            <div class="store-cta">
                <a href="<?php echo esc_url(get_permalink(wc_get_page_id('shop'))); ?>" class="store-btn">
                    View Full Store &rarr;
                </a>
            </div>
        </div>
    </section>

    <!-- ===== INQUIRY FORM ===== -->
    <section class="inquiry-section">
        <div class="container">
            <h2 class="section-title">Get In Touch</h2>
            <p class="section-sub">Have a question or a bulk order? Drop us a message!</p>

            <form class="inquiry-form" action="<?php echo esc_url(admin_url('admin-post.php')); ?>" method="POST">
                <input type="hidden" name="action" value="electromaker_inquiry">
                <?php wp_nonce_field('electromaker_inquiry_nonce', 'inquiry_nonce'); ?>

                <div class="form-row">
                    <div class="form-group">
                        <label for="inq_name">Your Name</label>
                        <input type="text" id="inq_name" name="inq_name" placeholder="John Doe" required>
                    </div>
                    <div class="form-group">
                        <label for="inq_email">Email Address</label>
                        <input type="email" id="inq_email" name="inq_email" placeholder="john@example.com" required>
                    </div>
                </div>

                <div class="form-group">
                    <label for="inq_phone">Phone Number (optional)</label>
                    <input type="tel" id="inq_phone" name="inq_phone" placeholder="+91 98765 43210">
                </div>

                <div class="form-group">
                    <label for="inq_message">Your Message</label>
                    <textarea id="inq_message" name="inq_message" rows="5" placeholder="Tell us what you need..."
                        required></textarea>
                </div>

                <button type="submit" class="submit-btn">Send Message &#9658;</button>
            </form>
        </div>
    </section>

</div><!-- .front-page-content -->

<!-- Hero Slider JS -->
<script>
    let currentSlide = 0;
    const slides = document.querySelectorAll('.slide');
    const dots = document.querySelectorAll('.dot');

    function showSlide(n) {
        slides.forEach(s => s.classList.remove('active'));
        dots.forEach(d => d.classList.remove('active'));
        currentSlide = (n + slides.length) % slides.length;
        slides[currentSlide].classList.add('active');
        dots[currentSlide].classList.add('active');
    }

    function moveSlide(dir) {
        showSlide(currentSlide + dir);
    }

    function goToSlide(n) {
        showSlide(n);
    }

    // Auto-slide every 4 seconds
    setInterval(() => moveSlide(1), 4000);
</script>

<?php get_footer(); ?>