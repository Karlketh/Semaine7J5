class EventMailer < ApplicationMailer
  def approved_email(event)
    @event = event
    @admin = event.admin
    mail(to: @admin.email,
         subject: "✅ Ton événement « #{@event.title} » a été publié !")
  end

  def rejected_email(event)
    @event = event
    @admin = event.admin
    mail(to: @admin.email,
         subject: "❌ Ton événement « #{@event.title} » a été refusé")
  end
end
