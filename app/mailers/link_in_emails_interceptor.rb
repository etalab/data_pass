class LinkInEmailsInterceptor
  def self.delivering_email(message)
    linkify_html_part(message)
  end

  def self.previewing_email(message)
    linkify_html_part(message)
  end

  private_class_method def self.linkify_html_part(message)
    return unless message.html_part

    message.html_part.body = link_email_addresses(link_urls(message.html_part.decoded))
    message.html_part.content_type = 'text/html; charset=UTF-8'
  end

  private_class_method def self.link_urls(html)
    ApplicationController.helpers.auto_link(html, link: :urls, html: { target: '_blank', rel: 'noopener noreferrer' }, sanitize: false)
  end

  private_class_method def self.link_email_addresses(html)
    ApplicationController.helpers.auto_link(html, link: :email_addresses, sanitize: false)
  end
end
