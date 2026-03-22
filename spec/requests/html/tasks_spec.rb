# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Tasks (HTML)", type: :request do
  let(:mop) { create_user(role: :mop) }
  let(:rop) { create_user(role: :rop) }
  let(:lead) { create_lead_for(mop) }

  it "РОП создаёт задачу на МОПа" do
    sign_in rop, scope: :user

    expect do
      post tasks_path,
           params: {
             task: {
               title: "Задача из HTML spec",
               assigned_to_id: mop.id,
               lead_id: lead.id,
               deadline: 1.week.from_now.to_date
             }
           }
    end.to change(Task, :count).by(1)

    expect(response).to redirect_to(tasks_path)
    expect(Task.last.assigned_to_id).to eq(mop.id)
  end

  it "МОП отмечает задачу выполненной" do
    task = Task.create!(
      title: "Сделать звонок",
      assigned_to: mop,
      created_by: rop,
      lead: lead,
      status: "open",
      deadline: 1.day.from_now
    )

    sign_in mop, scope: :user

    patch complete_task_path(task)

    expect(response).to redirect_to(tasks_path)
    task.reload
    expect(task.status).to eq("completed")
    expect(task.completed_at).to be_present
  end
end
