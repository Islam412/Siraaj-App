/// Contact links shown in the "تواصل مع المطور" screen. They are editable
/// from the admin dashboard and synced to every device.
class ContactLinkData {
  static List<Map<String, String>> defaultMaps() => [
        {
          'id': 'contact_portfolio',
          'title': 'معرض الأعمال',
          'subtitle': 'Portfolio',
          'value': 'islam-portfolio-phi.vercel.app',
          'url': 'https://islam-portfolio-phi.vercel.app/',
          'copyValue': '',
        },
        {
          'id': 'contact_github',
          'title': 'GitHub',
          'subtitle': 'المشاريع والأكواد',
          'value': 'github.com/Islam412',
          'url': 'https://github.com/Islam412',
          'copyValue': '',
        },
        {
          'id': 'contact_linkedin',
          'title': 'LinkedIn',
          'subtitle': 'الملف المهني',
          'value': 'linkedin.com/in/islam-hamdy-62a94826b',
          'url': 'https://www.linkedin.com/in/islam-hamdy-62a94826b/',
          'copyValue': '',
        },
        {
          'id': 'contact_facebook',
          'title': 'Facebook',
          'subtitle': 'صفحة إسلام حمدي',
          'value': 'Islam Hamdy',
          'url':
              'https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/?rdid=9h3iznnjA6GMPXz6&share_url=https%3A%2F%2Fwww.facebook.com%2Fshare%2F1CuCrx4qPs%2F',
          'copyValue': '',
        },
        {
          'id': 'contact_instagram',
          'title': 'Instagram',
          'subtitle': 'حساب إنستجرام',
          'value': '@islam_hamdy412',
          'url': 'https://www.instagram.com/islam_hamdy412',
          'copyValue': '',
        },
        {
          'id': 'contact_whatsapp',
          'title': 'واتساب',
          'subtitle': 'WhatsApp',
          'value': '01127782279',
          'url': 'https://wa.me/201127782279',
          'copyValue': '01127782279',
        },
        {
          'id': 'contact_phone',
          'title': 'الهاتف',
          'subtitle': 'Phone',
          'value': '01127782279',
          'url': 'tel:01127782279',
          'copyValue': '01127782279',
        },
        {
          'id': 'contact_email',
          'title': 'البريد الإلكتروني',
          'subtitle': 'Email',
          'value': 'islam.124.hamdy@gmail.com',
          'url': 'mailto:islam.124.hamdy@gmail.com',
          'copyValue': 'islam.124.hamdy@gmail.com',
        },
      ];
}
