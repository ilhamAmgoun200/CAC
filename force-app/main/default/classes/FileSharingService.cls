public class FileSharingService {
    public static String generatePublicLink(Id contentVersionId) {
        ContentDistribution cd = new ContentDistribution();
        cd.Name = 'Public File Link';
        cd.ContentVersionId = contentVersionId;
        cd.PreferencesAllowViewInBrowser = true;
        cd.PreferencesAllowOriginalDownload = true;
        insert cd;

        cd = [SELECT DistributionPublicUrl FROM ContentDistribution WHERE Id = :cd.Id LIMIT 1];
        System.debug(cd.DistributionPublicUrl);
        return cd.DistributionPublicUrl;
    }
}