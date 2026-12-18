class SettingPolicy < ApplicationPolicy
  def index?
    user.admin?
  end

  def edit?
    update?
  end

  def update?
    user.admin? && record.editable?
  end

  def confirm_destroy?
    destroy?
  end

  def destroy?
    update? && record.overridden?
  end
end
