
public with sharing class PostsApiController {

    @AuraEnabled(cacheable=true)
    public static List<Object> getPosts() {

        Http http = new Http();
        HttpRequest request = new HttpRequest();

        request.setEndpoint(
            'https://jsonplaceholder.typicode.com/posts'
        );

        request.setMethod('GET');
        request.setTimeout(20000);

        HttpResponse response;

        try {
            response = http.send(request);
        } catch (Exception e) {
            throw new AuraHandledException(
                'Unable to connect to the external API. Please try again.'
            );
        }

        if (response.getStatusCode() != 200) {
            throw new AuraHandledException(
                'API request failed. HTTP Status: ' +
                response.getStatusCode()
            );
        }

        try {
            Object result = JSON.deserializeUntyped(
                response.getBody()
            );

            if (!(result instanceof List<Object>)) {
                throw new AuraHandledException(
                    'Invalid API response format.'
                );
            }

            return (List<Object>) result;

        } catch (Exception e) {
            throw new AuraHandledException(
                'Unable to process the API response.'
            );
        }
    }
}
