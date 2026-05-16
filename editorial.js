document.addEventListener("DOMContentLoaded", function() {
    // 1. Intersection Observer for Fade-ins
    const faders = document.querySelectorAll('.blog-card, .category-card, .article-content p, .article-content img, .newsletter-cta, .copy-block, .fade-in');
    const appearOptions = { threshold: 0, rootMargin: "0px 0px -50px 0px" };
    const appearOnScroll = new IntersectionObserver(function(entries, observer) {
        entries.forEach(entry => {
            if (!entry.isIntersecting) return;
            entry.target.classList.add('appear');
            observer.unobserve(entry.target);
        });
    }, appearOptions);

    faders.forEach(fader => {
        fader.classList.add('fade-in');
        appearOnScroll.observe(fader);
    });

    // 2. Reading Progress Bar & Back to Top behavior
    window.addEventListener('scroll', function() {
        let winScroll = document.body.scrollTop || document.documentElement.scrollTop;
        let height = document.documentElement.scrollHeight - document.documentElement.clientHeight;
        
        let scrolled = (winScroll / height) * 100;
        let bar = document.getElementById("myBar");
        if (bar) {
            bar.style.width = scrolled + "%";
        }

        let backButton = document.getElementById("backToTop");
        if (backButton) {
            if (winScroll > 500) {
                backButton.classList.add("show");
            } else {
                backButton.classList.remove("show");
            }
        }
    });

    let backBtn = document.getElementById("backToTop");
    if(backBtn) {
        backBtn.addEventListener("click", () => {
            window.scrollTo({ top: 0, behavior: 'smooth' });
        });
    }

    // 3. Tag Filtering
    const filterBtns = document.querySelectorAll('.tag-btn');
    const blogCards = document.querySelectorAll('.blog-list .blog-card');
    
    if(filterBtns.length > 0) {
        filterBtns.forEach(btn => {
            btn.addEventListener('click', () => {
                filterBtns.forEach(b => b.classList.remove('active'));
                btn.classList.add('active');
                
                const filter = btn.getAttribute('data-filter');
                
                blogCards.forEach(card => {
                    if(filter === 'all' || card.getAttribute('data-tag') === filter) {
                        card.style.display = 'flex';
                        setTimeout(() => { card.style.opacity = '1'; }, 50);
                    } else {
                        card.style.opacity = '0';
                        setTimeout(() => { card.style.display = 'none'; }, 300);
                    }
                });
            });
        });
    }

    // 4. Liquid Page Transitions
    const links = document.querySelectorAll('a[href]');
    links.forEach(link => {
        link.addEventListener('click', function(e) {
            const target = this.getAttribute('href');
            if (target && !target.startsWith('http') && !target.startsWith('#') && !target.startsWith('mailto')) {
                e.preventDefault();
                document.body.classList.add('fade-out');
                setTimeout(() => {
                    window.location.href = target;
                }, 400); // Syncs with CSS fade-out transition
            }
        });
    });
});
