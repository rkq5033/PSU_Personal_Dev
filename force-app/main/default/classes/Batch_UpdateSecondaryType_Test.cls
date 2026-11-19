/*************************************************************************************************
 * Author : Prakarsh
 * Description : This batch is used to populate the Contact Secondary Types field on Contact record 
 *               based on certain conditions
 * Class : Batch_UpdateSecondaryType
 *                              Audit Log
 * Name             Date                Description
 * TCLARK           12/12/2025          ADO6958 Update test class to cover additional logic for 
 *                                      new Secondary Contact Type value on Contact.
 **************************************************************************************************/
@isTest
public class Batch_UpdateSecondaryType_Test {
    @testSetup
    static void createTestData(){
        List<Account> accountInsertList = new List<Account>();
        List<Account> accountForContactList = new List<Account>();
        List<Contact> contactInsertList = new List<Contact>();
        List<Contact> finalContactList = new List<Contact>();
        List<AQB__Education__c> educationInsertList = new List<AQB__Education__c>();
        List<AQB__VolunteerPosition__c> vpInsertList = new List<AQB__VolunteerPosition__c>();
        List<AQB__AlternateID__c> alternateIdInsertList = new List<AQB__AlternateID__c>();
        List<AQB__Membership__c> membInsertList = new List<AQB__Membership__c>();
        List<AQB__Employment__c> empInsertList = new List<AQB__Employment__c>();
        List<AQB__RelationshipContact__c> relContactInsertList = new List<AQB__RelationshipContact__c>();
        for(Integer i = 0; i < 7 ; i++){
            Account acc = new Account(name = 'Account ' + i);
            accountInsertList.add(acc);
        }
        Database.insert(accountInsertList, false);
        accountForContactList = [SELECT Id, Name FROM Account WHERE Id IN: accountInsertList];
        for(Integer i = 0; i<accountForContactList.size(); i++){
            Contact con = new Contact(FirstName = 'First Name ' + i, LastName = 'Last Name ' + i, 
                                      AccountId = accountForContactList[i].Id);
            contactInsertList.add(con);        
        }
        Database.insert(contactInsertList, false);
        finalContactList = [SELECT Id, FirstName, LastName, AccountId FROM Contact WHERE ID IN: contactInsertList 
                            ORDER BY Name];
        Id educationInstituionalRecTypeId = Schema.SObjectType.AQB__Education__c.getRecordTypeInfosByDeveloperName().get('Institutional').getRecordTypeId();
        Id educationInstituionalCertRecTypeId = Schema.SObjectType.AQB__Education__c.getRecordTypeInfosByDeveloperName().get('InstitutionalCertificate').getRecordTypeId();
        Id vpInstituionalCertRecTypeId = Schema.SObjectType.AQB__VolunteerPosition__c.getRecordTypeInfosByDeveloperName().get('InstitutionalVolunteer').getRecordTypeId();
        Id vpAffilOrgRecTypeId = Schema.SObjectType.AQB__VolunteerPosition__c.getRecordTypeInfosByDeveloperName().get('AffiliatedOrganizationVolunteer').getRecordTypeId();
        Id empInstituionalEmpRecTypeId = Schema.SObjectType.AQB__Employment__c.getRecordTypeInfosByDeveloperName().get('InstitutionalEmployer').getRecordTypeId();
        Id linkedConRecTypeId = Schema.SObjectType.AQB__RelationshipContact__c.getRecordTypeInfosByDeveloperName().get('Linked_Contact').getRecordTypeId();
        AQB__LLContactRole__c conRole = new AQB__LLContactRole__c (Name = 'Recruiting Contact');
        insert conRole;
        AQB__Education__c studentEdu = new AQB__Education__c(AQB__ContactId__c = finalContactList[0].Id, 
                                                            AQB__DegreeLevel__c = 'Masters',
                                                            AQB__StudentStatus__c = 'Active in Program',
                                                            RecordTypeId = educationInstituionalRecTypeId);
        educationInsertList.add(studentEdu);
        AQB__Education__c pastStudentEdu = new AQB__Education__c(AQB__ContactId__c = finalContactList[1].Id, 
                                                            AQB__DegreeLevel__c = 'Masters',
                                                            AQB__StudentStatus__c = 'Discontinued',
                                                            RecordTypeId = educationInstituionalRecTypeId);
        educationInsertList.add(pastStudentEdu);
        AQB__Education__c alumniEdu = new AQB__Education__c(AQB__ContactId__c = finalContactList[2].Id, 
                                                            AQB__DegreeLevel__c = 'Masters',
                                                            AQB__StudentStatus__c = 'Completed Program',
                                                            RecordTypeId = educationInstituionalRecTypeId);
        educationInsertList.add(alumniEdu);
        AQB__Education__c pshResidentEdu = new AQB__Education__c(AQB__ContactId__c = finalContactList[4].Id, 
                                                            AQB__DegreeLevel__c = 'Hershey Resident',
                                                            RecordTypeId = educationInstituionalRecTypeId);
        educationInsertList.add(pshResidentEdu);
        system.debug('finalContactList[6]>>> '+finalContactList[6]);
        AQB__Education__c certHolderEdu = new AQB__Education__c(AQB__ContactId__c = finalContactList[0].Id, 
                                                            AQB__StudentStatus__c = 'Completed Program',
                                                            AQB__DegreeLevel__c = 'Certificate',
                                                            RecordTypeId = educationInstituionalCertRecTypeId);
        educationInsertList.add(certHolderEdu);
        Database.insert(educationInsertList, true); 
        //insert certHolderEdu;
        AQB__VolunteerPosition__c pshFellowVP = new AQB__VolunteerPosition__c(RecordTypeId = vpInstituionalCertRecTypeId,
                                                                             AQB__ContactId__c = finalContactList[1].Id,
                                                                             AQB__Volunteer_Category__c = 'Affinity Volunteer',
                                                                             AQB__Volunteer_Position__c = 'PSH Fellow',
                                                                             AQB__StopDate__c = Date.today());
        vpInsertList.add(pshFellowVP); 
        AQB__VolunteerPosition__c boardOfTrusteesVP = new AQB__VolunteerPosition__c(RecordTypeId = vpInstituionalCertRecTypeId,
                                                                             AQB__ContactId__c = finalContactList[1].Id,
                                                                             AQB__Volunteer_Category__c = 'Board of Trustees',
                                                                             AQB__Volunteer_Position__c = 'Board of Trustee',
                                                                             AQB__StopDate__c = null);
        vpInsertList.add(boardOfTrusteesVP);
        AQB__VolunteerPosition__c emritusBoardOfTrusteesVP = new AQB__VolunteerPosition__c(RecordTypeId = vpInstituionalCertRecTypeId,
                                                                             AQB__ContactId__c = finalContactList[1].Id,
                                                                             AQB__Volunteer_Category__c = 'Board of Trustees',
                                                                             AQB__Volunteer_Position__c = 'Emeritus Board of Trustee',
                                                                             AQB__StopDate__c = null);
        vpInsertList.add(emritusBoardOfTrusteesVP);
        Database.insert(vpInsertList, false);
        AQB__VolunteerPosition__c affilOrgVP = new AQB__VolunteerPosition__c(RecordTypeId = vpAffilOrgRecTypeId,
                                                                             AQB__ContactId__c = finalContactList[1].Id,
                                                                             AQB__Volunteer_Category__c = 'Leadership',
                                                                             AQB__StopDate__c = Date.today());
        vpInsertList.add(affilOrgVP);
        Database.insert(vpInsertList, false);
        AQB__AlternateID__c alterId = new AQB__AlternateID__c(AQB__Type__c = 'Medicine Bridge ID', 
                                                              AQB__ContactReferenced__c = finalContactList[2].Id,
                                                              AQB__AlternateID__c = 'TestMedBridgeId');
        AQB__AlternateID__c alterId1 = new AQB__AlternateID__c(AQB__Type__c = 'Medicine Bridge ID', 
                                                              AQB__ContactReferenced__c = finalContactList[2].Id,
                                                              AQB__AlternateID__c = 'TestMedBridgeId1');
        alternateIdInsertList.add(alterId);
        alternateIdInsertList.add(alterId1);
        Database.insert(alternateIdInsertList, false);
        AQB__Membership__c memb = new AQB__Membership__c(AQB__ContactId__c = finalContactList[3].Id, AQB__Active__c = true);
        membInsertList.add(memb);
        Database.insert(membInsertList, false);
        AQB__Employment__c emp = new AQB__Employment__c(AQB__ContactId__c = finalContactList[4].Id, 
                                                        RecordTypeId = empInstituionalEmpRecTypeId,
                                                        AQB__EndDate__c = null,
                                                        AQB__Status__c = 'Current');
        empInsertList.add(emp);
        Database.insert(empInsertList, false);
        AQB__LLContactRole__c llConRole = [SELECT Id from AQB__LLContactRole__c WHERE Id =: conRole.Id];
        AQB__RelationshipContact__c relCon = new AQB__RelationshipContact__c(RecordTypeId = linkedConRecTypeId,
                                                                             AQB__ContactId__c = finalContactList[5].Id,
                                                                             AQB__ContactRole__c = llConRole.Id);
        Database.insert(relCon, false);
    }
    
    static testMethod void testSecondaryType(){
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_AddStudent(){
        List<AQB__Education__c> studentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE AQB__StudentStatus__c = 'Active in Program' AND
                                                     AQB__DegreeLevel__c = 'Masters' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: studentEduList[0].AQB__ContactId__c limit 1];
        con.AQB__SecondaryType__c = 'PSH Fellow';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemoveCH(){
        List<AQB__Education__c> studentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE AQB__StudentStatus__c = 'Completed Program' AND
                                                     RecordType.DeveloperName = 'InstitutionalCertificate'];
        studentEduList[0].AQB__DegreeLevel__c = 'Non-Degree';
        studentEduList[0].AQB__StudentStatus__c = 'Suspended';
        update studentEduList;
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: studentEduList[0].AQB__ContactId__c limit 1];
        con.AQB__SecondaryType__c = 'Certificate Holder';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemoveValues(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE AQB__StudentStatus__c = 'Active in Program' AND
                                                     AQB__DegreeLevel__c = 'Masters' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        pastStudentEduList[0].AQB__StudentStatus__c = 'Suspended';
        update pastStudentEduList;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_AddPSHResident2(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE
                                                     AQB__DegreeLevel__c = 'Hershey Resident' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: pastStudentEduList[0].AQB__ContactId__c LIMIT 1];
        con.AQB__SecondaryType__c = 'PSH Fellow';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemovePSHResident2(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE
                                                     AQB__DegreeLevel__c = 'Hershey Resident' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        pastStudentEduList[0].AQB__DegreeLevel__c = 'Masters';
        update pastStudentEduList;
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: pastStudentEduList[0].AQB__ContactId__c LIMIT 1];
        con.AQB__SecondaryType__c = 'PSH Resident';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_AddPSHFellow(){
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c, AQB__ContactId__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Affinity Volunteer' AND
                                             AQB__Volunteer_Position__c = 'PSH Fellow' LIMIT 1];
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE ID =: vp[0].AQB__ContactId__c];
        contactWithSecondaryType[0].AQB__SecondaryType__c = null;
        update contactWithSecondaryType;
        vp[0].AQB__StopDate__c = Date.today();
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemovePSHFellow(){
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 1' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Student;Past Student;PSH Fellow;PSH Resident;Certificate Holder;Penn State Employee;Recruiting Contact;Board of Trustees;Past Board of Trustees;Emeritus Board of Trustees;Past Emeritus  Board of Trustees;Volunteer;PSH Patient;PSAA Member';
        update contactWithSecondaryType;
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Affinity Volunteer' AND
                                             AQB__Volunteer_Position__c = 'PSH Fellow' LIMIT 1];
        vp[0].AQB__StopDate__c = Date.today().addDays(-10);
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_AddPastStudent(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE AQB__StudentStatus__c = 'Active in Program' AND
                                                     AQB__DegreeLevel__c = 'Masters' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        pastStudentEduList[0].AQB__StudentStatus__c = 'Suspended';
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 1' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Student';
        update pastStudentEduList;
        update contactWithSecondaryType;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_AddPSHResident(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE AQB__StudentStatus__c = 'Active in Program' AND
                                                     AQB__DegreeLevel__c = 'Masters' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        pastStudentEduList[0].AQB__DegreeLevel__c = 'Hershey Resident';
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 1' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Student;Certificate Holder';
        update pastStudentEduList;
        update contactWithSecondaryType;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemovePastStudent(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     WHERE AQB__StudentStatus__c = 'Discontinued' AND
                                                     AQB__DegreeLevel__c = 'Masters' AND
                                                     RecordType.DeveloperName = 'Institutional'];
        pastStudentEduList[0].AQB__StudentStatus__c = 'Active in Program';
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 2' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Past Student';
        update pastStudentEduList;
        update contactWithSecondaryType;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemoveEmeritus(){
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 1' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Student;Past Student;PSH Fellow;PSH Resident;Certificate Holder;Penn State Employee;Recruiting Contact;Board of Trustees;Past Board of Trustees;Emeritus Board of Trustees;Past Emeritus  Board of Trustees;Volunteer;PSH Patient;PSAA Member';
        update contactWithSecondaryType;
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Board of Trustees' AND
                                             AQB__Volunteer_Position__c = 'Emeritus Board of Trustee' LIMIT 1];
        vp[0].AQB__StopDate__c = Date.today();
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemoveTrustees(){
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 1' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Student;Past Student;PSH Fellow;PSH Resident;Certificate Holder;Penn State Employee;Recruiting Contact;Board of Trustees;Past Board of Trustees;Emeritus Board of Trustees;Past Emeritus  Board of Trustees;Volunteer;PSH Patient;PSAA Member';
        update contactWithSecondaryType;
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Board of Trustees' AND
                                             AQB__Volunteer_Position__c = 'Board of Trustee' LIMIT 1];
        vp[0].AQB__StopDate__c = Date.today();
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemoveTrusteesNoST(){
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Board of Trustees' AND
                                             AQB__Volunteer_Position__c = 'Board of Trustee' LIMIT 1];
        vp[0].AQB__StopDate__c = Date.today();
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_AddPSAAMember(){
        List<AQB__Membership__c> memb = [SELECT ID, AQB__Active__c, AQB__ContactId__c, AQB__StopDate__c
                                             FROM AQB__Membership__c
                                             LIMIT 1];
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE FirstName = 'First Name 5' LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'Student;Certificate Holder';
        update contactWithSecondaryType;
        memb[0].AQB__ContactId__c = contactWithSecondaryType[0].ID;
        update memb;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemovePSAAMember(){
        List<AQB__Membership__c> memb = [SELECT ID, AQB__Active__c, AQB__ContactId__c, AQB__StopDate__c
                                             FROM AQB__Membership__c
                                             LIMIT 1];
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE ID =: memb[0].AQB__ContactId__c LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'PSAA Member;';
        update contactWithSecondaryType;
        memb[0].AQB__Active__c = false;
        update memb;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_RemovePSAAMember2(){
        List<AQB__Education__c> pastStudentEduList = [SELECT Id, AQB__StudentStatus__c, AQB__DegreeLevel__c, AQB__ContactId__c,
                                                     RecordType.DeveloperName 
                                                     FROM AQB__Education__c
                                                     ];
        delete pastStudentEduList;
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c];
        delete vp;
        List<AQB__AlternateID__c> alterIdList = [SELECT Id from AQB__AlternateID__c];
        delete alterIdList;
        List<AQB__Membership__c> memb = [SELECT ID, AQB__Active__c, AQB__ContactId__c, AQB__StopDate__c
                                             FROM AQB__Membership__c
                                             LIMIT 1];
        List<Contact> contactWithSecondaryType = [SELECT Id, AQB__SecondaryType__c
                                                  FROM Contact
                                                  WHERE ID =: memb[0].AQB__ContactId__c LIMIT 1];
        contactWithSecondaryType[0].AQB__SecondaryType__c = 'PSAA Member';
        update contactWithSecondaryType;
        memb[0].AQB__Active__c = false;
        memb[0].AQB__StopDate__c = Date.today().addDays(-10);
        update memb;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    
    static testMethod void testSecondaryType_addVolunteer(){
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Board of Trustees' AND
                                             AQB__Volunteer_Position__c = 'Board of Trustee' LIMIT 1];
        vp[0].AQB__StopDate__c = Date.today().addDays(10);
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 
    
    static testMethod void testSecondaryType_addPSHPatient(){
        List<AQB__AlternateID__c> alternateIdList = [SELECT Id, AQB__Type__c, AQB__ContactReferenced__c
                                         FROM AQB__AlternateID__c
                                         WHERE AQB__Type__c = 'Medicine Bridge ID'];
        /*Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();*/
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: alternateIdList[0].AQB__ContactReferenced__c LIMIT 1];
        con.AQB__SecondaryType__c = 'PSAA Member';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 
    
    static testMethod void testSecondaryType_removePSHPatient(){
        List<AQB__AlternateID__c> alternateIdList = [SELECT Id, AQB__Type__c, AQB__ContactReferenced__c
                                         FROM AQB__AlternateID__c
                                         WHERE AQB__Type__c = 'Medicine Bridge ID'];
        for(AQB__AlternateID__c alterId : alternateIdList){
            alterId.AQB__Type__c = 'Access ID';
        }
        update alternateIdList;
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: alternateIdList[0].AQB__ContactReferenced__c LIMIT 1];
        con.AQB__SecondaryType__c = 'PSH Patient';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 
    
    static testMethod void testSecondaryType_removeRecruitingContact(){
        List<AQB__RelationshipContact__c> relationContact = [SELECT Id, AQB__ContactId__c
                                                             FROM AQB__RelationshipContact__c
                                                             ];
        delete relationContact;
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: relationContact[0].AQB__ContactId__c LIMIT 1];
        con.AQB__SecondaryType__c = 'Recruiting Contact';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 
    
    static testMethod void testSecondaryType_removeRecruitingContact2(){
        List<AQB__RelationshipContact__c> relationContact = [SELECT Id, AQB__ContactId__c
                                                             FROM AQB__RelationshipContact__c
                                                             ];
        delete relationContact;
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: relationContact[0].AQB__ContactId__c LIMIT 1];
        con.AQB__SecondaryType__c = 'Recruiting Contact;';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 
    
    static testMethod void testSecondaryType_removeRecruitingContact3(){
        List<AQB__LLContactRole__c> llCRList = [SELECT Id, Name FROM AQB__LLContactRole__c LIMIT 1];
        llCRList[0].Name = 'Non Recruting Contact';
        update llCRList;
        List<AQB__RelationshipContact__c> relationContact = [SELECT Id, AQB__ContactId__c
                                                             FROM AQB__RelationshipContact__c
                                                             ];
        Contact con = [SELECT Id, AQB__SecondaryType__c FROM Contact where id =: relationContact[0].AQB__ContactId__c LIMIT 1];
        con.AQB__SecondaryType__c = 'Recruiting Contact;';
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 

    static testMethod void testSecondaryType_addAffilLeader(){
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Leadership' LIMIT 1];
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
    static testMethod void testSecondaryType_addAffilLeader2(){
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, 
                                                AQB__ContactId__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Leadership' LIMIT 1];
        Contact con = [SELECT Id, AQB__SecondaryType__c from Contact
                        WHERE Id =: vp[0].AQB__ContactId__c];
        con.AQB__SecondaryType__c = null;
        update con;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    } 
    static testMethod void testSecondaryType_removeAffilLeader(){
        List<AQB__VolunteerPosition__c> vp = [SELECT ID, AQB__Volunteer_Category__c, AQB__Volunteer_Position__c, AQB__StopDate__c
                                             FROM AQB__VolunteerPosition__c
                                             WHERE AQB__Volunteer_Category__c = 'Leadership' LIMIT 1];
        vp[0].AQB__StopDate__c = null;
        update vp;
        Test.startTest();
            Database.executeBatch(new Batch_UpdateSecondaryType());
        Test.stopTest();
    }
}