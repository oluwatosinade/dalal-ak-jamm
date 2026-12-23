window.klaroConfig = {
  elementID: 'klaro',
  storageMethod: 'cookie',
  storageName: 'klaro',
  cookieExpiresAfterDays: 30,
  default: false,
  mustConsent: false,
  acceptAll: true,
  hideDeclineAll: false,
  hideLearnMore: false,

  lang: document.documentElement.lang.toLowerCase().startsWith('fr')
    ? 'fr'
    : 'en',

  translations: {
    en: {
      consentNotice: {
        description: 'We use essential cookies to make this site work. With your permission, we also use Google Analytics to understand how readers use Dalal ak jàmm.'
      },
      consentModal: {
        title: 'Cookie preferences',
        description: 'Choose whether to allow Google Analytics. You can change your choice at any time using Manage cookie preferences in the footer.'
      },
      purposes: {
        analytics: {
          title: 'Analytics',
          description: 'Helps us understand visits, page views, downloads and how readers use the site.'
        }
      }
    },
    fr: {
      consentNotice: {
        description: 'Nous utilisons des cookies essentiels au fonctionnement du site. Avec votre accord, nous utilisons également Google Analytics pour comprendre comment les lecteurs consultent Dalal ak jàmm.'
      },
      consentModal: {
        title: 'Préférences en matière de cookies',
        description: 'Choisissez si vous autorisez Google Analytics. Vous pouvez modifier votre choix à tout moment depuis le lien de gestion des préférences en bas de page.'
      },
      purposes: {
        analytics: {
          title: 'Statistiques',
          description: 'Nous aide à comprendre les visites, les pages consultées, les téléchargements et l’utilisation du site.'
        }
      }
    }
  },

  services: [
    {
      name: 'google-analytics',
      title: 'Google Analytics',
      purposes: ['analytics'],
      default: false,
      onlyOnce: true,

      translations: {
        en: {
          title: 'Google Analytics',
          description: 'Measures site usage, including page views, scrolling, downloads and outbound clicks.'
        },
        fr: {
          title: 'Google Analytics',
          description: 'Mesure l’utilisation du site, notamment les pages consultées, le défilement, les téléchargements et les clics vers des sites externes.'
        }
      },

      cookies: [
        /^_ga(_.*)?$/,
        /^_gid$/,
        /^_gat/
      ],

      onAccept: function () {
        window.dataLayer = window.dataLayer || [];
        window.gtag = function () {
          window.dataLayer.push(arguments);
        };

        window.gtag('consent', 'default', {
          ad_storage: 'denied',
          analytics_storage: 'denied',
          ad_user_data: 'denied',
          ad_personalization: 'denied'
        });

        window.gtag('set', 'ads_data_redaction', true);

        window.gtag('consent', 'update', {
          analytics_storage: 'granted'
        });

        if (!document.getElementById('gtm-script')) {
          window.dataLayer.push({
            'gtm.start': new Date().getTime(),
            event: 'gtm.js'
          });

          var script = document.createElement('script');
          script.id = 'gtm-script';
          script.async = true;
          script.src = 'https://www.googletagmanager.com/gtm.js?id=GTM-MBVWV3NS';

          var firstScript = document.getElementsByTagName('script')[0];
          firstScript.parentNode.insertBefore(script, firstScript);
        }
      },

      onDecline: function () {
        if (document.getElementById('gtm-script')) {
          window.location.reload();
        }
      }
    }
  ]
};
