
@IsTest
private class PostsApiControllerTest {

    // Mock for a successful API response
    private class SuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(200);
            response.setBody(
                '[{"userId":1,"id":1,"title":"Test Post","body":"This is a test post"}]'
            );
            return response;
        }
    }

    // Mock for an API error response
    private class ErrorMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(500);
            response.setBody('Internal Server Error');
            return response;
        }
    }

    // Mock for invalid JSON
    private class InvalidJsonMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(200);
            response.setBody('invalid json');
            return response;
        }
    }

    // Mock for an unexpected response format
    private class InvalidFormatMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(200);
            response.setBody('{"message":"Not a list"}');
            return response;
        }
    }

    // Mock for a connection failure
    private class ExceptionMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            throw new CalloutException('Simulated connection failure');
        }
    }

    // Test 1: Successful API call
    @IsTest
    static void testSuccessfulCallout() {
        Test.setMock(HttpCalloutMock.class, new SuccessMock());

        Test.startTest();
        List<Object> result = PostsApiController.getPosts();
        Test.stopTest();

        System.assertEquals(1, result.size());

        Map<String, Object> post =
            (Map<String, Object>) result[0];

        System.assertEquals('Test Post', post.get('title'));
    }

    // Test 2: API returns HTTP 500
    @IsTest
    static void testApiError() {
        Test.setMock(HttpCalloutMock.class, new ErrorMock());

        Test.startTest();

        Boolean exceptionThrown = false;

        try {
            PostsApiController.getPosts();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(true, exceptionThrown);
    }

    // Test 3: API returns invalid JSON
    @IsTest
    static void testInvalidJson() {
        Test.setMock(HttpCalloutMock.class, new InvalidJsonMock());

        Test.startTest();

        Boolean exceptionThrown = false;

        try {
            PostsApiController.getPosts();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(true, exceptionThrown);
    }

    // Test 4: API returns an unexpected response format
    @IsTest
    static void testInvalidResponseFormat() {
        Test.setMock(HttpCalloutMock.class, new InvalidFormatMock());

        Test.startTest();

        Boolean exceptionThrown = false;

        try {
            PostsApiController.getPosts();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(true, exceptionThrown);
    }

    // Test 5: API connection failure
    @IsTest
    static void testCalloutException() {
        Test.setMock(HttpCalloutMock.class, new ExceptionMock());

        Test.startTest();

        Boolean exceptionThrown = false;

        try {
            PostsApiController.getPosts();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(true, exceptionThrown);
    }
}
