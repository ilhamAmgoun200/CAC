trigger ContentDocumentLink_Trigger on ContentDocumentLink (after insert, before delete) 
{
     
    if(Trigger.isAfter){

        if(Trigger.isInsert){
            
            ContentDocuments_Handler.ChangeDocumentLink_Title(Trigger.New , Trigger.newMap.keySet());
  
        }       
    }
    

}