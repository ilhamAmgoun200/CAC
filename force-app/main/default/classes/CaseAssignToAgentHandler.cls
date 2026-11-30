public class CaseAssignToAgentHandler {
    
    public static void assignToAgent(List<Case> newCases) {
        
        List<User> agentUsers = [
            SELECT Id 
            FROM User 
            WHERE Username = 'agent_aida@00dve000001vfgh1745927904.ext'
            AND IsActive = true
            LIMIT 1
        ];
        
        if(agentUsers.isEmpty()) return;
        
        for(Case c : newCases) {
            c.OwnerId = agentUsers[0].Id;
        }
    }
}