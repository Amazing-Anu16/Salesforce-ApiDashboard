import { LightningElement } from 'lwc';

import getPosts from
    '@salesforce/apex/PostsApiController.getPosts';

export default class PostsDashboard extends LightningElement {

    allPosts = [];
    searchTerm = '';
    selectedUserId = 'all';

    isLoading = false;
    hasLoaded = false;
    errorMessage = '';

    columns = [
        {
            label: 'Post ID',
            fieldName: 'id',
            type: 'number'
        },
        {
            label: 'User ID',
            fieldName: 'userId',
            type: 'number'
        },
        {
            label: 'Title',
            fieldName: 'title',
            type: 'text',
            wrapText: true
        },
        {
            label: 'Content',
            fieldName: 'body',
            type: 'text',
            wrapText: true
        }
    ];

    connectedCallback() {
        this.loadPosts();
    }

    async loadPosts() {

        this.isLoading = true;
        this.errorMessage = '';

        try {

            const result = await getPosts();

            this.allPosts = result;

            this.hasLoaded = true;

        } catch (error) {

            this.allPosts = [];

            this.errorMessage =
                error.body?.message ||
                error.message ||
                'Something went wrong while fetching data.';

        } finally {

            this.isLoading = false;

        }
    }

    handleRefresh() {
        this.loadPosts();
    }

    handleSearch(event) {

        this.searchTerm =
            event.target.value.toLowerCase();

    }

    handleUserChange(event) {

        this.selectedUserId = event.detail.value;

    }

    get totalPosts() {
        return this.allPosts.length;
    }

    get userOptions() {

        const userIds = [
            ...new Set(
                this.allPosts.map(post =>
                    String(post.userId)
                )
            )
        ].sort((a, b) => Number(a) - Number(b));

        return [
            {
                label: 'All Users',
                value: 'all'
            },
            ...userIds.map(id => ({
                label: 'User ' + id,
                value: id
            }))
        ];

    }

    get filteredPosts() {

        return this.allPosts.filter(post => {

            const matchesSearch =
                post.title.toLowerCase().includes(
                    this.searchTerm
                ) ||
                post.body.toLowerCase().includes(
                    this.searchTerm
                );

            const matchesUser =
                this.selectedUserId === 'all' ||
                String(post.userId) === this.selectedUserId;

            return matchesSearch && matchesUser;

        });

    }

    get filteredCount() {
        return this.filteredPosts.length;
    }

    get hasPosts() {
        return this.filteredPosts.length > 0;
    }

    get showEmptyMessage() {

        return this.hasLoaded &&
            !this.isLoading &&
            !this.errorMessage &&
            this.filteredPosts.length === 0;

    }

}
