class Molecules::WalletRegistry::DelayComponentPreview < ViewComponent::Preview
  def on_time
    render_submitted(1.day.ago)
  end

  def warning
    render_submitted(6.days.ago)
  end

  def overdue
    render_submitted(15.days.ago)
  end

  private

  def render_submitted(submitted_at)
    render Molecules::WalletRegistry::DelayComponent.new(deadline: WalletRegistry::VerificationDeadline.new(submitted_at:))
  end
end
