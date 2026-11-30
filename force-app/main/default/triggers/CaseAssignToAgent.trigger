trigger CaseAssignToAgent on Case (before insert) {
    CaseAssignToAgentHandler.assignToAgent(Trigger.new);
}