global class BA004_CloturerDS_schedulable  implements schedulable
{
    global void execute(SchedulableContext sc)
    {
        BA004_CloturerDossierSinistre b = new BA004_CloturerDossierSinistre(); //ur batch class
        database.executebatch(b);
    }
}