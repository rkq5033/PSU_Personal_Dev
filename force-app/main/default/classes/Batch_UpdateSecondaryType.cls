/*******************
 * 
 * Organization : HCG
 * Author : Prakarsh
 * Description : This batch is used to populate the Contact Secondary Types field on Contact record based on certain conditions
 * Test class : Batch_UpdateSecondaryType_Test
 * 
 ****************/

 global class Batch_UpdateSecondaryType implements Database.Batchable<SObject>, Schedulable {
    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([select id, AQB__SecondaryType__c,AccountId,
                                         Account.RecordType.DeveloperName, AQB__Type__c from Contact 
                                         // WHERE ID in ('0037500000RnIfKAAV','0037500000RmxVqAAJ') 
                                        ]);
    }
    
    global void execute(Database.BatchableContext bc, List<Contact> conList){
        List<Contact> conUpdateList = new List<Contact>();
        Map<Id, Contact> contactUpdateMap = new Map<Id, Contact>();
        Map<Id, Contact> contactMap = new Map<Id, Contact>();
        Set<Id> activeContactEduIdSet = new Set<Id>();
        Map<Id, List<AQB__Education__c>> contactIdEducationListMap = new Map<Id, List<AQB__Education__c>>();
        Map<Id, List<AQB__VolunteerPosition__c>> contactIdVPListMap = new Map<Id, List<AQB__VolunteerPosition__c>>();
        Map<Id, List<AQB__Employment__c>> contactIdEmploymentListMap = new Map<Id, List<AQB__Employment__c>>();
        Map<Id, List<AQB__RelationshipContact__c>> contactIdRelationContactListMap = new Map<Id, List<AQB__RelationshipContact__c>>();
        Map<Id, List<AQB__AlternateID__c>> contactIdAlternateIdListMap = new Map<Id, List<AQB__AlternateID__c>>();
        Map<Id, List<AQB__Membership__c>> contactIdMembershipListMap = new Map<Id, List<AQB__Membership__c>>();
        if(conList.size()>0){
            contactMap.putAll(conList);
        }
        for(AQB__AlternateID__c altIds : [SELECT Id, AQB__Type__c, AQB__ContactReferenced__c
                                         FROM AQB__AlternateID__c
                                         WHERE AQB__Type__c = 'Medicine Bridge ID' AND
                                         AQB__ContactReferenced__c IN: contactMap.keySet()]){
            if(!contactIdAlternateIdListMap.containsKey(altIds.AQB__ContactReferenced__c)){
                contactIdAlternateIdListMap.put(altIds.AQB__ContactReferenced__c, new List<AQB__AlternateID__c>{altIds});                                        
            }
            else{
                contactIdAlternateIdListMap.get(altIds.AQB__ContactReferenced__c).add(altIds);
            }
        }
        for(AQB__Membership__c memb : [SELECT Id, AQB__ContactId__c, AQB__Active__c, AQB__StopDate__c
                                      FROM AQB__Membership__c
                                      WHERE (AQB__Active__c = true or AQB__StopDate__c = null or 
                                             AQB__StopDate__c > today) AND
                                      AQB__ContactId__c IN: contactMap.keySet()]){
            if(!contactIdMembershipListMap.containsKey(memb.AQB__ContactId__c)){
                contactIdMembershipListMap.put(memb.AQB__ContactId__c, new List<AQB__Membership__c>{memb});                                   
            }
            else{
                contactIdMembershipListMap.get(memb.AQB__ContactId__c).add(memb);
            }                              
        }
        for(AQB__Education__c edu : [SELECT Id, RecordType.DeveloperName, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c
                                    FROM AQB__Education__c
                                    WHERE AQB__ContactId__c IN: contactMap.keySet() /*AND
                                    (RecordType.DeveloperName = 'Institutional' OR 
                                     RecordType.DeveloperName = 'InstitutionalCertificate')*/]){
            if(!contactIdEducationListMap.containsKey(edu.AQB__ContactId__c)){
                contactIdEducationListMap.put(edu.AQB__ContactId__c, new List<AQB__Education__c>{edu});
            }
            else{
                contactIdEducationListMap.get(edu.AQB__ContactId__c).add(edu);
            }
        }
        /*for(AQB__Education__c edu : [SELECT Id, AQB__StudentStatus__c, AQB__ContactId__c
                                    FROM AQB__Education__c
                                    WHERE AQB__ContactId__c IN: contactMap.keySet() AND
                                    AQB__StudentStatus__c = 'Active in Program']){
            activeContactEduIdSet.add(edu.AQB__ContactId__c);                                
        }*/
        for(AQB__VolunteerPosition__c vp : [SELECT Id, RecordType.DeveloperName, AQB__Volunteer_Category__c,        
                                            AQB__Volunteer_Position__c, AQB__StopDate__c, AQB__ContactId__c 
                                            FROM AQB__VolunteerPosition__c
                                            WHERE AQB__ContactId__c IN: contactMap.keySet()]){
            if(!contactIdVPListMap.containsKey(vp.AQB__ContactId__c)){
                contactIdVPListMap.put(vp.AQB__ContactId__c, new List<AQB__VolunteerPosition__c>{vp});
            }
            else{
                contactIdVPListMap.get(vp.AQB__ContactId__c).add(vp);
            }
        }
        for(AQB__Employment__c emp : [SELECT Id, RecordType.DeveloperName, AQB__Status__c, AQB__EndDate__c, AQB__ContactId__c 
                                        FROM AQB__Employment__c
                                        WHERE AQB__ContactId__c IN: contactMap.keySet()]){
            if(!contactIdEmploymentListMap.containsKey(emp.AQB__ContactId__c)){
                contactIdEmploymentListMap.put(emp.AQB__ContactId__c, new List<AQB__Employment__c>{emp});
            }
            else{
                contactIdEmploymentListMap.get(emp.AQB__ContactId__c).add(emp);
            }
        }
        for(AQB__RelationshipContact__c relCon : [SELECT Id, AQB__ContactRole__c, AQB__ContactId__c, 
                                                  RecordType.DeveloperName, AQB__ContactRole__r.Name,
                                                  AQB__Relationship__c, AQB__EndDate__c        
                                                  FROM AQB__RelationshipContact__c
                                                  WHERE AQB__ContactId__c IN: contactMap.keySet() /*AND
                                                  RecordType.DeveloperName = 'Linked_Contact' AND
                                                  AQB__ContactRole__r.Name = 'Recruiting Contact'*/]){
            if(!contactIdRelationContactListMap.containsKey(relCon.AQB__ContactId__c)){
                contactIdRelationContactListMap.put(relCon.AQB__ContactId__c, new List<AQB__RelationshipContact__c>{relCon});
            }
            else{
                contactIdRelationContactListMap.get(relCon.AQB__ContactId__c).add(relCon);
            }
        }
        for(Id contId : contactMap.keySet()){
            Contact tempCon = contactMap.get(contId);
            Boolean isActiveStudent = false;
            Map<Id, Boolean> contactIdStudentEduMap = new Map<Id, Boolean>();
            Map<Id, Boolean> contactIdPastStudentEduMap = new Map<Id, Boolean>();
            Map<Id, Boolean> contactIdAlumniEduMap = new Map<Id, Boolean>();
            Map<Id, Boolean> contactIdPSHResidentEduMap = new Map<Id, Boolean>();
            Map<Id, Boolean> contactIdCertHolderEduMap = new Map<Id, Boolean>();
            if(contactIdEducationListMap.size()>0 && contactIdEducationListMap.containsKey(contId)){
                for(AQB__Education__c edu : contactIdEducationListMap.get(contId)){
                    if(!contactIdStudentEduMap.containsKey(contId)){
                        contactIdStudentEduMap.put(contId, false);
                        contactIdPastStudentEduMap.put(contId, false);
                        contactIdAlumniEduMap.put(contId, false);
                        contactIdPSHResidentEduMap.put(contId, false);
                        contactIdCertHolderEduMap.put(contId, false);
                    }
                    if(edu.RecordType.DeveloperName.equals('Institutional') || 
                       edu.RecordType.DeveloperName.equals('InstitutionalCertificate')){
                        if(String.isNotBlank(edu.AQB__DegreeLevel__c) && 
                           String.isNotBlank(edu.AQB__StudentStatus__c) &&
                           !edu.AQB__DegreeLevel__c.equals('Non-Degree') && 
                           !edu.AQB__DegreeLevel__c.equals('Professional') && 
                           !edu.AQB__DegreeLevel__c.equals('Hershey Resident') &&
                           edu.AQB__StudentStatus__c.equals('Active in Program')){
                            contactIdStudentEduMap.put(tempCon.Id, true);
                        }
                        else if(String.isNotBlank(edu.AQB__DegreeLevel__c) && 
                           String.isNotBlank(edu.AQB__StudentStatus__c) &&
                           !edu.AQB__DegreeLevel__c.equals('Non-Degree') && 
                           !edu.AQB__DegreeLevel__c.equals('Professional') && 
                           !edu.AQB__DegreeLevel__c.equals('Hershey Resident') &&
                           (edu.AQB__StudentStatus__c.equals('Deceased') ||
                           edu.AQB__StudentStatus__c.equals('Leave of Absence') ||
                           edu.AQB__StudentStatus__c.equals('Discontinued') ||
                           edu.AQB__StudentStatus__c.equals('Suspended'))){
                            contactIdPastStudentEduMap.put(tempCon.Id, true);
                        }
                        if(edu.RecordType.DeveloperName.equals('Institutional') &&
                           String.isNotBlank(edu.AQB__StudentStatus__c) &&
                           String.isNotBlank(edu.AQB__DegreeLevel__c) &&
                           !edu.AQB__DegreeLevel__c.equals('Non-Degree') && 
                           !edu.AQB__DegreeLevel__c.equals('Professional') && 
                           !edu.AQB__DegreeLevel__c.equals('Hershey Resident') &&
                           edu.AQB__StudentStatus__c.equals('Completed Program')){
                            contactIdAlumniEduMap.put(tempCon.Id, true);       
                        }
                        if(edu.RecordType.DeveloperName.equals('Institutional') &&
                           String.isNotBlank(edu.AQB__DegreeLevel__c) &&
                           edu.AQB__DegreeLevel__c.equals('Hershey Resident')
                          ){
                            contactIdPSHResidentEduMap.put(tempCon.Id, true);          
                        }   
                        if(edu.RecordType.DeveloperName.equals('InstitutionalCertificate') && 
                           String.isNotBlank(edu.AQB__DegreeLevel__c) && 
                           String.isNotBlank(edu.AQB__StudentStatus__c) &&
                           !edu.AQB__DegreeLevel__c.equals('Non-Degree') && 
                           !edu.AQB__DegreeLevel__c.equals('Professional') && 
                           !edu.AQB__DegreeLevel__c.equals('Hershey Resident') && 
                           edu.AQB__StudentStatus__c.equals('Completed Program')){
                            contactIdCertHolderEduMap.put(contId, true);       
                        }   
                    }
                }
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                   contactIdStudentEduMap.get(tempCon.Id) && 
                   !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Student')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Student';
                    conUpdateList.add(tempCon);   
                }
                else if(String.isBlank(tempCon.AQB__SecondaryType__c) &&
                        contactIdStudentEduMap.get(tempCon.Id)){
                    tempCon.AQB__SecondaryType__c = 'Student';    
                    conUpdateList.add(tempCon);        
                }
                else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        contactIdStudentEduMap.get(tempCon.Id) && 
                        !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Student')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Student';
                    conUpdateList.add(tempCon);        
                }
                else if(String.isBlank(tempCon.AQB__SecondaryType__c) &&
                        contactIdStudentEduMap.get(tempCon.Id)){
                    tempCon.AQB__SecondaryType__c = 'Student';    
                    conUpdateList.add(tempCon);        
                }
                else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                   !contactIdStudentEduMap.get(tempCon.Id) && 
                   isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Student') &&
                   tempCon.AQB__SecondaryType__c.contains('Student;')
                   ){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Student;','');
                    conUpdateList.add(tempCon);   
                }
                else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                       !contactIdStudentEduMap.get(tempCon.Id) && 
                       isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Student') &&
                       tempCon.AQB__SecondaryType__c.contains('Student')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Student','');
                    conUpdateList.add(tempCon);       
                }
                //Logic for adding and removing Past Student
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                   contactIdPastStudentEduMap.get(tempCon.Id) && 
                   !contactIdStudentEduMap.get(tempCon.Id) && 
                   !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Student')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Past Student';    
                    conUpdateList.add(tempCon);   
                }
                else if(String.isBlank(tempCon.AQB__SecondaryType__c) &&
                        contactIdPastStudentEduMap.get(tempCon.Id) &&
                       !contactIdStudentEduMap.get(tempCon.Id)){
                    tempCon.AQB__SecondaryType__c = 'Past Student';
                    conUpdateList.add(tempCon);       
                }
                else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                   !contactIdPastStudentEduMap.get(tempCon.Id) && 
                   isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Student') &&
                   tempCon.AQB__SecondaryType__c.contains('Past Student;')
                   ){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Student;',''); 
                    conUpdateList.add(tempCon);   
                }
                else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                       !contactIdStudentEduMap.get(tempCon.Id) && 
                       isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Student') &&
                       tempCon.AQB__SecondaryType__c.contains('Past Student')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Student',''); 
                    conUpdateList.add(tempCon);       
                }
                if(String.isBlank(tempCon.AQB__Type__c) &&
                   contactIdAlumniEduMap.get(tempCon.Id)){
                    tempCon.AQB__Type__c = 'Alumni';
                    conUpdateList.add(tempCon);   
                }
                else if(!contactIdAlumniEduMap.get(tempCon.Id)){
                    tempCon.AQB__Type__c = '';
                    conUpdateList.add(tempCon);   
                }
                if(contactIdPSHResidentEduMap.containsKey(tempCon.Id) &&
                  contactIdPSHResidentEduMap.get(tempCon.Id)){
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                       !tempCon.AQB__SecondaryType__c.Contains('PSH Resident')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';PSH Resident';
                        conUpdateList.add(tempCon);
                    }
                    else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                        tempCon.AQB__SecondaryType__c = 'PSH Resident';
                        conUpdateList.add(tempCon);
                    }
                }
                else if(!contactIdPSHResidentEduMap.get(tempCon.Id)){
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                       tempCon.AQB__SecondaryType__c.contains('PSH Resident;')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSH Resident;','');
                        conUpdateList.add(tempCon);
                    }
                    else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                            tempCon.AQB__SecondaryType__c.contains('PSH Resident')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSH Resident','');
                        conUpdateList.add(tempCon);
                    }
                }
                if(contactIdCertHolderEduMap.get(tempCon.Id)){
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                       !tempCon.AQB__SecondaryType__c.Contains('Certificate Holder')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Certificate Holder';
                        conUpdateList.add(tempCon);
                    }
                    else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                        tempCon.AQB__SecondaryType__c = 'Certificate Holder';
                        conUpdateList.add(tempCon);
                    }
                }
                else if(!contactIdCertHolderEduMap.get(tempCon.Id)){
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Certificate Holder;')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Certificate Holder;','');
                        conUpdateList.add(tempCon);
                    }
                    else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Certificate Holder')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Certificate Holder','');
                        conUpdateList.add(tempCon);
                    }
                }
            }
            //Logic to add PSH Patient
            if(contactIdAlternateIdListMap.size()>0 && contactIdAlternateIdListMap.containsKey(contId)){
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                  !tempCon.AQB__SecondaryType__c.contains('PSH Patient')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';PSH Patient';
                    conUpdateList.add(tempCon);  
                }
                else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                    tempCon.AQB__SecondaryType__c = 'PSH Patient';
                    conUpdateList.add(tempCon);  
                }
            }//Logic to remove PSH Patient
            else if((contactIdAlternateIdListMap.size()>0 && !contactIdAlternateIdListMap.containsKey(contId))
                   || contactIdAlternateIdListMap.size()==0){
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                  tempCon.AQB__SecondaryType__c.contains('PSH Patient;')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSH Patient;','');
                    conUpdateList.add(tempCon);  
                }
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                  tempCon.AQB__SecondaryType__c.contains('PSH Patient')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSH Patient','');
                    conUpdateList.add(tempCon);  
                }
            }
            //Logic to add PSAA Member
            system.debug('contactIdMembershipListMap>>> '+contactIdMembershipListMap);
            system.debug('tempCon.AQB__SecondaryType__c>>> '+tempCon.AQB__SecondaryType__c);
            if(contactIdMembershipListMap.size()>0 && contactIdMembershipListMap.containsKey(contId)){
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                  !tempCon.AQB__SecondaryType__c.contains('PSAA Member')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';PSAA Member';
                    conUpdateList.add(tempCon);  
                }
                else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                    tempCon.AQB__SecondaryType__c = 'PSAA Member';
                    conUpdateList.add(tempCon);  
                }
            }//Logic to remove PSAA Member
            else if((contactIdMembershipListMap.size()>0 && !contactIdMembershipListMap.containsKey(contId)) ||
                   contactIdMembershipListMap.size() == 0){
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                  tempCon.AQB__SecondaryType__c.contains('PSAA Member;')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSAA Member;','');
                    conUpdateList.add(tempCon);  
                }
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                  tempCon.AQB__SecondaryType__c.contains('PSAA Member')){
                    tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSAA Member','');
                    conUpdateList.add(tempCon);  
                }
            }
            if(contactIdVPListMap.size()>0 && contactIdVPListMap.containsKey(contId)){
                for(AQB__VolunteerPosition__c vp : contactIdVPListMap.get(contId)){
                    //if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer')){
                        //Logic to add PSH Fellow
                    if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                        String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                        String.isNotBlank(vp.AQB__Volunteer_Position__c) &&
                        vp.AQB__Volunteer_Category__c.equals('Affinity Volunteer') && 
                        vp.AQB__Volunteer_Position__c.equals('PSH Fellow') && 
                        (vp.AQB__StopDate__c == null || vp.AQB__StopDate__c > Date.today())){
                            if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                            !tempCon.AQB__SecondaryType__c.Contains('PSH Fellow')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';PSH Fellow';
                            conUpdateList.add(tempCon);
                            continue;
                        }
                        else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'PSH Fellow';
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }//Logic to remove PSH Fellow
                    else if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                            String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                            String.isNotBlank(vp.AQB__Volunteer_Position__c) &&
                            vp.AQB__Volunteer_Category__c.equals('Affinity Volunteer') && 
                            vp.AQB__Volunteer_Position__c.equals('PSH Fellow') &&
                            vp.AQB__StopDate__c != null && vp.AQB__StopDate__c <= Date.today()){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                            tempCon.AQB__SecondaryType__c.contains('PSH Fellow;')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSH Fellow;','');
                            conUpdateList.add(tempCon);
                            continue;
                        }
                        else if(String.isNotBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('PSH Fellow','');
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }
                    //Logic to add Board of Trustees
                    if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                        String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                        String.isNotBlank(vp.AQB__Volunteer_Position__c) &&
                        vp.AQB__Volunteer_Category__c.equals('Board of Trustees') && 
                        vp.AQB__Volunteer_Position__c.equals('Board of Trustee') && vp.AQB__StopDate__c == null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) //&& 
                            //!tempCon.AQB__SecondaryType__c.Contains('Board of Trustees')
                            ){
                            if(isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Board of Trustees')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Board of Trustees;','');
                            }
                            if(!tempCon.AQB__SecondaryType__c.Contains('Board of Trustees')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Board of Trustees';      
                            }
                            conUpdateList.add(tempCon);
                            continue;   
                        }
                        else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Board of Trustees';
                            if(isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Board of Trustees')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Board of Trustees;','');
                            }
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }//Logic to remove Board of Trustees and add Past Board of Trustees
                    else if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                            String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                            String.isNotBlank(vp.AQB__Volunteer_Position__c) &&
                            vp.AQB__Volunteer_Category__c.equals('Board of Trustees') && 
                            vp.AQB__Volunteer_Position__c.equals('Board of Trustee') && vp.AQB__StopDate__c != null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                            isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Board of Trustees')
                        ){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Board of Trustees;','Past Board of Trustees;');
                            conUpdateList.add(tempCon);
                            continue;
                        }
                        else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                                isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Board of Trustees')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Board of Trustees','Past Board of Trustees');
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }
                    //Logic to add Emeritus Board of Trustees
                    if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                        String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                        String.isNotBlank(vp.AQB__Volunteer_Position__c) &&
                        vp.AQB__Volunteer_Category__c.equals('Board of Trustees') && 
                        vp.AQB__Volunteer_Position__c.equals('Emeritus Board of Trustee') && 
                        vp.AQB__StopDate__c == null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) //&& 
                            //!tempCon.AQB__SecondaryType__c.Contains('Emeritus Board of Trustee')
                            ){
                            if(isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Emeritus Board of Trustee')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Emeritus Board of Trustee;','');
                            }
                            if(!tempCon.AQB__SecondaryType__c.Contains('Emeritus Board of Trustee')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Emeritus Board of Trustee';    
                            }
                            conUpdateList.add(tempCon);
                            continue;   
                        }
                        else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Emeritus Board of Trustee';
                            if(isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Emeritus Board of Trustee')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Emeritus Board of Trustee;','');
                            }
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }//Logic to remove Emeritus Board of Trustees and add Past Emeritus Board of Trustees
                    else if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                            String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                            String.isNotBlank(vp.AQB__Volunteer_Position__c) &&
                            vp.AQB__Volunteer_Category__c.equals('Board of Trustees') && 
                            vp.AQB__Volunteer_Position__c.equals('Emeritus Board of Trustee') && 
                            vp.AQB__StopDate__c != null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                            isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Emeritus Board of Trustee')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Emeritus Board of Trustee;','Past Emeritus Board of Trustee;');
                            conUpdateList.add(tempCon);
                            continue;    
                        }
                        else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                                isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Emeritus Board of Trustee')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Emeritus Board of Trustee','Past Emeritus Board of Trustee');
                            conUpdateList.add(tempCon);
                            continue;         
                        }
                    }
                    //Logic to add Volunteer
                    if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                        (vp.AQB__StopDate__c == null || vp.AQB__StopDate__c > Date.today())){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                            !tempCon.AQB__SecondaryType__c.Contains('Volunteer')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Volunteer';
                            conUpdateList.add(tempCon);
                            continue;   
                        }
                        else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Volunteer';
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }//Logic to remove Volunteer
                    else if(vp.RecordType.DeveloperName.equals('InstitutionalVolunteer') &&
                        vp.AQB__StopDate__c != null && vp.AQB__StopDate__c <= Date.today()){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                            tempCon.AQB__SecondaryType__c.contains('Volunteer;')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Volunteer;','');
                            conUpdateList.add(tempCon);
                            continue;    
                        }
                        else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                                tempCon.AQB__SecondaryType__c.contains('Volunteer')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Volunteer','');
                            conUpdateList.add(tempCon);
                            continue;         
                        }
                    }
                //}
                    if(vp.RecordType.DeveloperName.equals('AffiliatedOrganizationVolunteer') &&
                        String.isNotBlank(vp.AQB__Volunteer_Category__c) &&
                        vp.AQB__Volunteer_Category__c.equals('Leadership') && 
                        vp.AQB__StopDate__c != null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                            !tempCon.AQB__SecondaryType__c.contains('Affiliated Group Leader')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Affiliated Group Leader';
                            conUpdateList.add(tempCon);
                            continue;
                        }
                        else{
                            tempCon.AQB__SecondaryType__c = 'Affiliated Group Leader';
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }
                    else{
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                            tempCon.AQB__SecondaryType__c.contains('Affiliated Group Leader')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Affiliated Group Leader;', '');
                            conUpdateList.add(tempCon);
                            continue;
                        }
                        else{
                            tempCon.AQB__SecondaryType__c = null;
                            conUpdateList.add(tempCon);
                            continue;
                        }
                    }
                }
            }
            if(contactIdEmploymentListMap.size() > 0 && contactIdEmploymentListMap.containsKey(contId)){
                for(AQB__Employment__c emp : contactIdEmploymentListMap.get(contId)){
                    if(emp.RecordType.DeveloperName.equals('InstitutionalEmployer') && String.isNotBlank(emp.AQB__Status__c) &&
                       (emp.AQB__Status__c.equals('Current') || emp.AQB__Status__c.equals('Part Time')) && 
                       emp.AQB__EndDate__c == null){
                        //Logic to add
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                           !tempCon.AQB__SecondaryType__c.Contains('Penn State Employee')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Penn State Employee';
                            conUpdateList.add(tempCon);
                        }
                        else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Penn State Employee';
                            conUpdateList.add(tempCon);
                        }
                    }//Logic to remove Penn State Employee
                    else{
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                           tempCon.AQB__SecondaryType__c.contains('Penn State Employee;')){
                           tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Penn State Employee;','');
                           conUpdateList.add(tempCon);
                        }
                        else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                                tempCon.AQB__SecondaryType__c.contains('Penn State Employee')){
                           tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Penn State Employee','');
                           conUpdateList.add(tempCon);
                        }
                    }
                }
            }
            if(contactIdRelationContactListMap.size() > 0 && contactIdRelationContactListMap.containsKey(contId)){
                for(AQB__RelationshipContact__c relCon : contactIdRelationContactListMap.get(contId)){
                //Logic to add Recruiting Contact
                    if(relCon.AQB__ContactRole__c != null && relCon.RecordType.DeveloperName.equals('Linked_Contact') && 
                       relCon.AQB__ContactRole__r.Name.equals('Recruiting Contact')){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                           !tempCon.AQB__SecondaryType__c.Contains('Recruiting Contact')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Recruiting Contact';
                            conUpdateList.add(tempCon);
                        }
                        else if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Recruiting Contact';
                            conUpdateList.add(tempCon);
                        }
                    }
                    //Logic for removing Recruiting Contact
                    else{
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                           tempCon.AQB__SecondaryType__c.Contains('Recruiting Contact')){
                           if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                              tempCon.AQB__SecondaryType__c.contains('Recruiting Contact;')){
                               tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Recruiting Contact;','');
                               conUpdateList.add(tempCon);
                           }
                           else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                                   tempCon.AQB__SecondaryType__c.contains('Recruiting Contact')){
                               tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Recruiting Contact','');
                               conUpdateList.add(tempCon);
                           }
                       }
                    }
                    /*if(relCon.AQB__Relationship__c.equals('Parent/Child') && relCon.AQB__EndDate__c == null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                        !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Parent')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Parent';
                            conUpdateList.add(tempCon);
                        }
                        if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Parent';
                            conUpdateList.add(tempCon);
                        }
                    }
                    else if(relCon.AQB__Relationship__c.equals('Parent/Child') && relCon.AQB__EndDate__c != null){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                        !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Past Parent')){
                            if(isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Parent')){
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Parent','');
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Past Parent';
                                conUpdateList.add(tempCon);
                            }
                            else{
                                tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Past Parent';
                                conUpdateList.add(tempCon);
                            }
                        }
                        if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Past Parent';
                            conUpdateList.add(tempCon);
                        }    
                    }
                    if(relCon.AQB__Relationship__c.equals('Child/Parent') && 
                        activeContactEduIdSet.contains(relCon.AQB__ContactId__c)){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                        !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Parent')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c + ';Parent';
                            conUpdateList.add(tempCon);
                        }
                        if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = 'Parent';
                            conUpdateList.add(tempCon);
                        }
                    }
                    else if(!relCon.AQB__Relationship__c.equals('Child/Parent') || 
                        !activeContactEduIdSet.contains(relCon.AQB__ContactId__c)){
                        if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                        !isExactStringPresent(tempCon.AQB__SecondaryType__c, 'Parent')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Parent;', '');
                        }
                        if(String.isBlank(tempCon.AQB__SecondaryType__c)){
                            tempCon.AQB__SecondaryType__c = null;
                        }
                    }*/
                }
            }
            else{
                if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                   tempCon.AQB__SecondaryType__c.Contains('Recruiting Contact')){
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Recruiting Contact;')){
                            tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Recruiting Contact;','');
                            conUpdateList.add(tempCon);
                    }
                    else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Recruiting Contact')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Recruiting Contact','');
                        conUpdateList.add(tempCon);
                    }
                }
                /*if(String.isNotBlank(tempCon.AQB__SecondaryType__c) && 
                   tempCon.AQB__SecondaryType__c.Contains('Parent')){
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Parent;')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Parent;','');
                        conUpdateList.add(tempCon);
                    }
                    if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Past Parent;')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Parent;','');
                        conUpdateList.add(tempCon);
                    }
                    else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Parent')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Parent','');
                        conUpdateList.add(tempCon);
                    }
                    else if(String.isNotBlank(tempCon.AQB__SecondaryType__c) &&
                        tempCon.AQB__SecondaryType__c.contains('Past Parent')){
                        tempCon.AQB__SecondaryType__c = tempCon.AQB__SecondaryType__c.replace('Past Parent','');
                        conUpdateList.add(tempCon);
                    }
                }*/
            }
        }
        if(conUpdateList.size()>0){
            contactUpdateMap.putAll(conUpdateList);
            Database.update(contactUpdateMap.values());
        }
    }
    global void finish(Database.BatchableContext bc){
        
    }
    global void execute(SchedulableContext sc) {
        /*Batch_UpdateSecondaryType b = new Batch_UpdateSecondaryType();
        database.executebatch(b);*/
    }
    public Boolean isExactStringPresent(String text, String exactString) {
        // Check if the text contains the exact string and is not part of another word
        if (text != null && exactString != null) {
            // Split the text into words
            List<String> words = text.split(';');
            // Check for exact match
            for (String word : words) {
                if (word.equals(exactString)) {
                    return true;
                }
            }
        }
        return false;
    }
}