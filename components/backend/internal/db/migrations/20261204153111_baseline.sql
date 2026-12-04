-- +goose Up
-- create "answers" table
CREATE TABLE "answers" ("id" uuid NOT NULL, "value" character varying NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "question_id" uuid NOT NULL, "user_id" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "answer_question_id_user_id" to table: "answers"
CREATE UNIQUE INDEX "answer_question_id_user_id" ON "answers" ("question_id", "user_id");
-- create "hackathons" table
CREATE TABLE "hackathons" ("id" uuid NOT NULL, "name" character varying NOT NULL, "starts_at" timestamptz NULL, "ends_at" timestamptz NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "deleted_at" timestamptz NULL, "visibility" character varying NOT NULL, "description" text NULL, "logo" character varying NULL, "phase_current_of" uuid NULL, "user_created_hackathons" uuid NOT NULL, "user_modified_hackathons" uuid NOT NULL, "user_deleted_hackathons" uuid NULL, PRIMARY KEY ("id"));
-- create index "hackathon_ends_at" to table: "hackathons"
CREATE INDEX "hackathon_ends_at" ON "hackathons" ("ends_at");
-- create index "hackathon_starts_at" to table: "hackathons"
CREATE INDEX "hackathon_starts_at" ON "hackathons" ("starts_at");
-- create index "hackathon_visibility" to table: "hackathons"
CREATE INDEX "hackathon_visibility" ON "hackathons" ("visibility");
-- create index "hackathons_name_key" to table: "hackathons"
CREATE UNIQUE INDEX "hackathons_name_key" ON "hackathons" ("name") WHERE (deleted_at IS NULL);
-- create "hackathon_invites" table
CREATE TABLE "hackathon_invites" ("id" uuid NOT NULL, "created_at" timestamptz NOT NULL, "revoked_at" timestamptz NULL, "token" uuid NOT NULL, "note" character varying NULL, "expires_at" timestamptz NULL, "hackathon_invite_hackathon" uuid NOT NULL, "user_created_hackathon_invites" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "hackathon_invites_token_key" to table: "hackathon_invites"
CREATE UNIQUE INDEX "hackathon_invites_token_key" ON "hackathon_invites" ("token");
-- create "hackathon_states" table
CREATE TABLE "hackathon_states" ("id" uuid NOT NULL, "registrations_enabled" boolean NOT NULL DEFAULT false, "voting_enabled" boolean NOT NULL DEFAULT false, "propose_projects_enabled" boolean NOT NULL DEFAULT false, "set_team_preferences_enabled" boolean NOT NULL DEFAULT false, "create_project_submissions_enabled" boolean NOT NULL DEFAULT false, "view_results_enabled" boolean NOT NULL DEFAULT false, "view_teams_enabled" boolean NOT NULL DEFAULT false, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "hackathon_state" uuid NOT NULL, "current_phase_id" uuid NULL, "user_modified_states" uuid NULL, PRIMARY KEY ("id"));
-- create index "current_phase_id" to table: "hackathon_states"
CREATE UNIQUE INDEX "current_phase_id" ON "hackathon_states" ("current_phase_id");
-- create index "hackathon_states_current_phase_id_key" to table: "hackathon_states"
CREATE UNIQUE INDEX "hackathon_states_current_phase_id_key" ON "hackathon_states" ("current_phase_id");
-- create index "hackathon_states_hackathon_state_key" to table: "hackathon_states"
CREATE UNIQUE INDEX "hackathon_states_hackathon_state_key" ON "hackathon_states" ("hackathon_state");
-- create "pages" table
CREATE TABLE "pages" ("id" uuid NOT NULL, "title" character varying NOT NULL, "content" text NOT NULL, "visible" boolean NOT NULL DEFAULT true, "order" bigint NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "hackathon_pages" uuid NOT NULL, "phase_page" uuid NULL, "user_created_pages" uuid NOT NULL, "user_modified_pages" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "page_order" to table: "pages"
CREATE INDEX "page_order" ON "pages" ("order");
-- create index "page_visible" to table: "pages"
CREATE INDEX "page_visible" ON "pages" ("visible");
-- create index "pages_phase_page_key" to table: "pages"
CREATE UNIQUE INDEX "pages_phase_page_key" ON "pages" ("phase_page");
-- create "participants" table
CREATE TABLE "participants" ("is_waiting" boolean NOT NULL DEFAULT true, "created_at" timestamptz NOT NULL, "hackathon_id" uuid NOT NULL, "user_id" uuid NOT NULL, PRIMARY KEY ("user_id", "hackathon_id"));
-- create "phases" table
CREATE TABLE "phases" ("id" uuid NOT NULL, "starts_at" timestamptz NULL, "ends_at" timestamptz NULL, "name" character varying NOT NULL, "description" text NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "capabilities" jsonb NULL, "hackathon_phases" uuid NOT NULL, "user_created_phases" uuid NOT NULL, "user_modified_phases" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "phase_ends_at" to table: "phases"
CREATE INDEX "phase_ends_at" ON "phases" ("ends_at");
-- create index "phase_name" to table: "phases"
CREATE INDEX "phase_name" ON "phases" ("name");
-- create index "phase_starts_at" to table: "phases"
CREATE INDEX "phase_starts_at" ON "phases" ("starts_at");
-- create "projects" table
CREATE TABLE "projects" ("id" uuid NOT NULL, "title" character varying NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "status" character varying NOT NULL, "image" character varying NULL, "description" text NOT NULL, "hackathon_projects" uuid NOT NULL, "track_projects" uuid NULL, "user_created_projects" uuid NOT NULL, "user_modified_projects" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "project_status" to table: "projects"
CREATE INDEX "project_status" ON "projects" ("status");
-- create index "project_title" to table: "projects"
CREATE INDEX "project_title" ON "projects" ("title");
-- create "project_comments" table
CREATE TABLE "project_comments" ("id" uuid NOT NULL, "text" text NOT NULL, "created_at" timestamptz NOT NULL, "project_comments" uuid NOT NULL, "user_project_comments" uuid NOT NULL, PRIMARY KEY ("id"));
-- create "questions" table
CREATE TABLE "questions" ("id" uuid NOT NULL, "key" character varying NOT NULL, "label" character varying NOT NULL, "data_type" character varying NOT NULL, "mandatory" boolean NOT NULL DEFAULT false, "public_answers" boolean NOT NULL DEFAULT false, "order" bigint NOT NULL DEFAULT 0, "options" jsonb NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "hackathon_id" uuid NOT NULL, "user_created_questions" uuid NOT NULL, "user_modified_questions" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "question_key_hackathon_id" to table: "questions"
CREATE UNIQUE INDEX "question_key_hackathon_id" ON "questions" ("key", "hackathon_id");
-- create index "question_order" to table: "questions"
CREATE INDEX "question_order" ON "questions" ("order");
-- create "submissions" table
CREATE TABLE "submissions" ("id" uuid NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "result" character varying NULL, "attachment_folder_url" character varying NULL, "description" character varying NULL, "status" character varying NOT NULL, "version" bigint NOT NULL, "project_submissions" uuid NOT NULL, "team_submissions" uuid NOT NULL, "user_created_submissions" uuid NOT NULL, "user_modified_submissions" uuid NULL, PRIMARY KEY ("id"));
-- create index "submission_version_project_submissions_team_submissions" to table: "submissions"
CREATE UNIQUE INDEX "submission_version_project_submissions_team_submissions" ON "submissions" ("version", "project_submissions", "team_submissions");
-- create "teams" table
CREATE TABLE "teams" ("id" uuid NOT NULL, "name" character varying NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "description" text NULL, "project_teams" uuid NOT NULL, "user_created_teams" uuid NOT NULL, "user_modified_teams" uuid NULL, PRIMARY KEY ("id"));
-- create "team_participants" table
CREATE TABLE "team_participants" ("created_at" timestamptz NOT NULL, "team_id" uuid NOT NULL, "user_id" uuid NOT NULL, PRIMARY KEY ("user_id", "team_id"));
-- create "tracks" table
CREATE TABLE "tracks" ("id" uuid NOT NULL, "name" character varying NOT NULL, "description" text NOT NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "hackathon_tracks" uuid NULL, "user_created_tracks" uuid NOT NULL, "user_modified_tracks" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "track_name_hackathon_tracks" to table: "tracks"
CREATE UNIQUE INDEX "track_name_hackathon_tracks" ON "tracks" ("name", "hackathon_tracks");
-- create "users" table
CREATE TABLE "users" ("id" uuid NOT NULL, "username" character varying NOT NULL, "keycloak_id" character varying NOT NULL, "display_name" character varying NULL DEFAULT '', "email" character varying NULL DEFAULT '', "renku" character varying NULL DEFAULT '', "github" character varying NULL DEFAULT '', "linkedin" character varying NULL DEFAULT '', "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, PRIMARY KEY ("id"));
-- create index "users_keycloak_id_key" to table: "users"
CREATE UNIQUE INDEX "users_keycloak_id_key" ON "users" ("keycloak_id");
-- create "votes" table
CREATE TABLE "votes" ("id" uuid NOT NULL, "vote_type" character varying NOT NULL, "value" bigint NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "submission_votes" uuid NULL, "user_votes" uuid NOT NULL, "vote_category_votes" uuid NOT NULL, PRIMARY KEY ("id"));
-- create index "vote_vote_category_votes_user_votes_submission_votes" to table: "votes"
CREATE UNIQUE INDEX "vote_vote_category_votes_user_votes_submission_votes" ON "votes" ("vote_category_votes", "user_votes", "submission_votes");
-- create "vote_categories" table
CREATE TABLE "vote_categories" ("id" uuid NOT NULL, "name" character varying NOT NULL, "description" text NULL, "voting_method" character varying NOT NULL, "voter_type" character varying NOT NULL, "max_points" bigint NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "hackathon_vote_categories" uuid NOT NULL, PRIMARY KEY ("id"));
-- create "vote_results" table
CREATE TABLE "vote_results" ("id" uuid NOT NULL, "position" bigint NOT NULL, "title" character varying NULL, "created_at" timestamptz NOT NULL, "modified_at" timestamptz NOT NULL, "submission_vote_results" uuid NOT NULL, "vote_category_results" uuid NOT NULL, PRIMARY KEY ("id"));
-- create "hackathon_owners" table
CREATE TABLE "hackathon_owners" ("hackathon_id" uuid NOT NULL, "user_id" uuid NOT NULL, PRIMARY KEY ("hackathon_id", "user_id"));
-- create "user_preferred_projects" table
CREATE TABLE "user_preferred_projects" ("user_id" uuid NOT NULL, "project_id" uuid NOT NULL, PRIMARY KEY ("user_id", "project_id"));
-- create "user_jury_categories" table
CREATE TABLE "user_jury_categories" ("user_id" uuid NOT NULL, "vote_category_id" uuid NOT NULL, PRIMARY KEY ("user_id", "vote_category_id"));
-- modify "answers" table
ALTER TABLE "answers" ADD CONSTRAINT "answers_questions_answers" FOREIGN KEY ("question_id") REFERENCES "questions" ("id") ON UPDATE NO ACTION ON DELETE CASCADE, ADD CONSTRAINT "answers_users_registration_answers" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE CASCADE;
-- modify "hackathons" table
ALTER TABLE "hackathons" ADD CONSTRAINT "hackathons_phases_current_of" FOREIGN KEY ("phase_current_of") REFERENCES "phases" ("id") ON UPDATE NO ACTION ON DELETE SET NULL, ADD CONSTRAINT "hackathons_users_created_hackathons" FOREIGN KEY ("user_created_hackathons") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "hackathons_users_deleted_hackathons" FOREIGN KEY ("user_deleted_hackathons") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "hackathons_users_modified_hackathons" FOREIGN KEY ("user_modified_hackathons") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "hackathon_invites" table
ALTER TABLE "hackathon_invites" ADD CONSTRAINT "hackathon_invites_hackathons_hackathon" FOREIGN KEY ("hackathon_invite_hackathon") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "hackathon_invites_users_created_hackathon_invites" FOREIGN KEY ("user_created_hackathon_invites") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "hackathon_states" table
ALTER TABLE "hackathon_states" ADD CONSTRAINT "hackathon_states_hackathons_state" FOREIGN KEY ("hackathon_state") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "hackathon_states_phases_current_state" FOREIGN KEY ("current_phase_id") REFERENCES "phases" ("id") ON UPDATE NO ACTION ON DELETE SET NULL, ADD CONSTRAINT "hackathon_states_users_modified_states" FOREIGN KEY ("user_modified_states") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "pages" table
ALTER TABLE "pages" ADD CONSTRAINT "pages_hackathons_pages" FOREIGN KEY ("hackathon_pages") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "pages_phases_page" FOREIGN KEY ("phase_page") REFERENCES "phases" ("id") ON UPDATE NO ACTION ON DELETE SET NULL, ADD CONSTRAINT "pages_users_created_pages" FOREIGN KEY ("user_created_pages") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "pages_users_modified_pages" FOREIGN KEY ("user_modified_pages") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "participants" table
ALTER TABLE "participants" ADD CONSTRAINT "participants_hackathons_hackathon" FOREIGN KEY ("hackathon_id") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "participants_users_user" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION;
-- modify "phases" table
ALTER TABLE "phases" ADD CONSTRAINT "phases_hackathons_phases" FOREIGN KEY ("hackathon_phases") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "phases_users_created_phases" FOREIGN KEY ("user_created_phases") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "phases_users_modified_phases" FOREIGN KEY ("user_modified_phases") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "projects" table
ALTER TABLE "projects" ADD CONSTRAINT "projects_hackathons_projects" FOREIGN KEY ("hackathon_projects") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "projects_tracks_projects" FOREIGN KEY ("track_projects") REFERENCES "tracks" ("id") ON UPDATE NO ACTION ON DELETE SET NULL, ADD CONSTRAINT "projects_users_created_projects" FOREIGN KEY ("user_created_projects") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "projects_users_modified_projects" FOREIGN KEY ("user_modified_projects") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "project_comments" table
ALTER TABLE "project_comments" ADD CONSTRAINT "project_comments_projects_comments" FOREIGN KEY ("project_comments") REFERENCES "projects" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "project_comments_users_project_comments" FOREIGN KEY ("user_project_comments") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "questions" table
ALTER TABLE "questions" ADD CONSTRAINT "questions_hackathons_questions" FOREIGN KEY ("hackathon_id") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "questions_users_created_questions" FOREIGN KEY ("user_created_questions") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "questions_users_modified_questions" FOREIGN KEY ("user_modified_questions") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "submissions" table
ALTER TABLE "submissions" ADD CONSTRAINT "submissions_projects_submissions" FOREIGN KEY ("project_submissions") REFERENCES "projects" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "submissions_teams_submissions" FOREIGN KEY ("team_submissions") REFERENCES "teams" ("id") ON UPDATE NO ACTION ON DELETE CASCADE, ADD CONSTRAINT "submissions_users_created_submissions" FOREIGN KEY ("user_created_submissions") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "submissions_users_modified_submissions" FOREIGN KEY ("user_modified_submissions") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "teams" table
ALTER TABLE "teams" ADD CONSTRAINT "teams_projects_teams" FOREIGN KEY ("project_teams") REFERENCES "projects" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "teams_users_created_teams" FOREIGN KEY ("user_created_teams") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "teams_users_modified_teams" FOREIGN KEY ("user_modified_teams") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "team_participants" table
ALTER TABLE "team_participants" ADD CONSTRAINT "team_participants_teams_team" FOREIGN KEY ("team_id") REFERENCES "teams" ("id") ON UPDATE NO ACTION ON DELETE CASCADE, ADD CONSTRAINT "team_participants_users_user" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE CASCADE;
-- modify "tracks" table
ALTER TABLE "tracks" ADD CONSTRAINT "tracks_hackathons_tracks" FOREIGN KEY ("hackathon_tracks") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE SET NULL, ADD CONSTRAINT "tracks_users_created_tracks" FOREIGN KEY ("user_created_tracks") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "tracks_users_modified_tracks" FOREIGN KEY ("user_modified_tracks") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT;
-- modify "votes" table
ALTER TABLE "votes" ADD CONSTRAINT "votes_submissions_votes" FOREIGN KEY ("submission_votes") REFERENCES "submissions" ("id") ON UPDATE NO ACTION ON DELETE SET NULL, ADD CONSTRAINT "votes_users_votes" FOREIGN KEY ("user_votes") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE RESTRICT, ADD CONSTRAINT "votes_vote_categories_votes" FOREIGN KEY ("vote_category_votes") REFERENCES "vote_categories" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION;
-- modify "vote_categories" table
ALTER TABLE "vote_categories" ADD CONSTRAINT "vote_categories_hackathons_vote_categories" FOREIGN KEY ("hackathon_vote_categories") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION;
-- modify "vote_results" table
ALTER TABLE "vote_results" ADD CONSTRAINT "vote_results_submissions_vote_results" FOREIGN KEY ("submission_vote_results") REFERENCES "submissions" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION, ADD CONSTRAINT "vote_results_vote_categories_results" FOREIGN KEY ("vote_category_results") REFERENCES "vote_categories" ("id") ON UPDATE NO ACTION ON DELETE NO ACTION;
-- modify "hackathon_owners" table
ALTER TABLE "hackathon_owners" ADD CONSTRAINT "hackathon_owners_hackathon_id" FOREIGN KEY ("hackathon_id") REFERENCES "hackathons" ("id") ON UPDATE NO ACTION ON DELETE CASCADE, ADD CONSTRAINT "hackathon_owners_user_id" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE CASCADE;
-- modify "user_preferred_projects" table
ALTER TABLE "user_preferred_projects" ADD CONSTRAINT "user_preferred_projects_project_id" FOREIGN KEY ("project_id") REFERENCES "projects" ("id") ON UPDATE NO ACTION ON DELETE CASCADE, ADD CONSTRAINT "user_preferred_projects_user_id" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE CASCADE;
-- modify "user_jury_categories" table
ALTER TABLE "user_jury_categories" ADD CONSTRAINT "user_jury_categories_user_id" FOREIGN KEY ("user_id") REFERENCES "users" ("id") ON UPDATE NO ACTION ON DELETE CASCADE, ADD CONSTRAINT "user_jury_categories_vote_category_id" FOREIGN KEY ("vote_category_id") REFERENCES "vote_categories" ("id") ON UPDATE NO ACTION ON DELETE CASCADE;

-- +goose Down
-- reverse: modify "user_jury_categories" table
ALTER TABLE "user_jury_categories" DROP CONSTRAINT "user_jury_categories_vote_category_id", DROP CONSTRAINT "user_jury_categories_user_id";
-- reverse: modify "user_preferred_projects" table
ALTER TABLE "user_preferred_projects" DROP CONSTRAINT "user_preferred_projects_user_id", DROP CONSTRAINT "user_preferred_projects_project_id";
-- reverse: modify "hackathon_owners" table
ALTER TABLE "hackathon_owners" DROP CONSTRAINT "hackathon_owners_user_id", DROP CONSTRAINT "hackathon_owners_hackathon_id";
-- reverse: modify "vote_results" table
ALTER TABLE "vote_results" DROP CONSTRAINT "vote_results_vote_categories_results", DROP CONSTRAINT "vote_results_submissions_vote_results";
-- reverse: modify "vote_categories" table
ALTER TABLE "vote_categories" DROP CONSTRAINT "vote_categories_hackathons_vote_categories";
-- reverse: modify "votes" table
ALTER TABLE "votes" DROP CONSTRAINT "votes_vote_categories_votes", DROP CONSTRAINT "votes_users_votes", DROP CONSTRAINT "votes_submissions_votes";
-- reverse: modify "tracks" table
ALTER TABLE "tracks" DROP CONSTRAINT "tracks_users_modified_tracks", DROP CONSTRAINT "tracks_users_created_tracks", DROP CONSTRAINT "tracks_hackathons_tracks";
-- reverse: modify "team_participants" table
ALTER TABLE "team_participants" DROP CONSTRAINT "team_participants_users_user", DROP CONSTRAINT "team_participants_teams_team";
-- reverse: modify "teams" table
ALTER TABLE "teams" DROP CONSTRAINT "teams_users_modified_teams", DROP CONSTRAINT "teams_users_created_teams", DROP CONSTRAINT "teams_projects_teams";
-- reverse: modify "submissions" table
ALTER TABLE "submissions" DROP CONSTRAINT "submissions_users_modified_submissions", DROP CONSTRAINT "submissions_users_created_submissions", DROP CONSTRAINT "submissions_teams_submissions", DROP CONSTRAINT "submissions_projects_submissions";
-- reverse: modify "questions" table
ALTER TABLE "questions" DROP CONSTRAINT "questions_users_modified_questions", DROP CONSTRAINT "questions_users_created_questions", DROP CONSTRAINT "questions_hackathons_questions";
-- reverse: modify "project_comments" table
ALTER TABLE "project_comments" DROP CONSTRAINT "project_comments_users_project_comments", DROP CONSTRAINT "project_comments_projects_comments";
-- reverse: modify "projects" table
ALTER TABLE "projects" DROP CONSTRAINT "projects_users_modified_projects", DROP CONSTRAINT "projects_users_created_projects", DROP CONSTRAINT "projects_tracks_projects", DROP CONSTRAINT "projects_hackathons_projects";
-- reverse: modify "phases" table
ALTER TABLE "phases" DROP CONSTRAINT "phases_users_modified_phases", DROP CONSTRAINT "phases_users_created_phases", DROP CONSTRAINT "phases_hackathons_phases";
-- reverse: modify "participants" table
ALTER TABLE "participants" DROP CONSTRAINT "participants_users_user", DROP CONSTRAINT "participants_hackathons_hackathon";
-- reverse: modify "pages" table
ALTER TABLE "pages" DROP CONSTRAINT "pages_users_modified_pages", DROP CONSTRAINT "pages_users_created_pages", DROP CONSTRAINT "pages_phases_page", DROP CONSTRAINT "pages_hackathons_pages";
-- reverse: modify "hackathon_states" table
ALTER TABLE "hackathon_states" DROP CONSTRAINT "hackathon_states_users_modified_states", DROP CONSTRAINT "hackathon_states_phases_current_state", DROP CONSTRAINT "hackathon_states_hackathons_state";
-- reverse: modify "hackathon_invites" table
ALTER TABLE "hackathon_invites" DROP CONSTRAINT "hackathon_invites_users_created_hackathon_invites", DROP CONSTRAINT "hackathon_invites_hackathons_hackathon";
-- reverse: modify "hackathons" table
ALTER TABLE "hackathons" DROP CONSTRAINT "hackathons_users_modified_hackathons", DROP CONSTRAINT "hackathons_users_deleted_hackathons", DROP CONSTRAINT "hackathons_users_created_hackathons", DROP CONSTRAINT "hackathons_phases_current_of";
-- reverse: modify "answers" table
ALTER TABLE "answers" DROP CONSTRAINT "answers_users_registration_answers", DROP CONSTRAINT "answers_questions_answers";
-- reverse: create "user_jury_categories" table
DROP TABLE "user_jury_categories";
-- reverse: create "user_preferred_projects" table
DROP TABLE "user_preferred_projects";
-- reverse: create "hackathon_owners" table
DROP TABLE "hackathon_owners";
-- reverse: create "vote_results" table
DROP TABLE "vote_results";
-- reverse: create "vote_categories" table
DROP TABLE "vote_categories";
-- reverse: create index "vote_vote_category_votes_user_votes_submission_votes" to table: "votes"
DROP INDEX "vote_vote_category_votes_user_votes_submission_votes";
-- reverse: create "votes" table
DROP TABLE "votes";
-- reverse: create index "users_keycloak_id_key" to table: "users"
DROP INDEX "users_keycloak_id_key";
-- reverse: create "users" table
DROP TABLE "users";
-- reverse: create index "track_name_hackathon_tracks" to table: "tracks"
DROP INDEX "track_name_hackathon_tracks";
-- reverse: create "tracks" table
DROP TABLE "tracks";
-- reverse: create "team_participants" table
DROP TABLE "team_participants";
-- reverse: create "teams" table
DROP TABLE "teams";
-- reverse: create index "submission_version_project_submissions_team_submissions" to table: "submissions"
DROP INDEX "submission_version_project_submissions_team_submissions";
-- reverse: create "submissions" table
DROP TABLE "submissions";
-- reverse: create index "question_order" to table: "questions"
DROP INDEX "question_order";
-- reverse: create index "question_key_hackathon_id" to table: "questions"
DROP INDEX "question_key_hackathon_id";
-- reverse: create "questions" table
DROP TABLE "questions";
-- reverse: create "project_comments" table
DROP TABLE "project_comments";
-- reverse: create index "project_title" to table: "projects"
DROP INDEX "project_title";
-- reverse: create index "project_status" to table: "projects"
DROP INDEX "project_status";
-- reverse: create "projects" table
DROP TABLE "projects";
-- reverse: create index "phase_starts_at" to table: "phases"
DROP INDEX "phase_starts_at";
-- reverse: create index "phase_name" to table: "phases"
DROP INDEX "phase_name";
-- reverse: create index "phase_ends_at" to table: "phases"
DROP INDEX "phase_ends_at";
-- reverse: create "phases" table
DROP TABLE "phases";
-- reverse: create "participants" table
DROP TABLE "participants";
-- reverse: create index "pages_phase_page_key" to table: "pages"
DROP INDEX "pages_phase_page_key";
-- reverse: create index "page_visible" to table: "pages"
DROP INDEX "page_visible";
-- reverse: create index "page_order" to table: "pages"
DROP INDEX "page_order";
-- reverse: create "pages" table
DROP TABLE "pages";
-- reverse: create index "hackathon_states_hackathon_state_key" to table: "hackathon_states"
DROP INDEX "hackathon_states_hackathon_state_key";
-- reverse: create index "hackathon_states_current_phase_id_key" to table: "hackathon_states"
DROP INDEX "hackathon_states_current_phase_id_key";
-- reverse: create index "current_phase_id" to table: "hackathon_states"
DROP INDEX "current_phase_id";
-- reverse: create "hackathon_states" table
DROP TABLE "hackathon_states";
-- reverse: create index "hackathon_invites_token_key" to table: "hackathon_invites"
DROP INDEX "hackathon_invites_token_key";
-- reverse: create "hackathon_invites" table
DROP TABLE "hackathon_invites";
-- reverse: create index "hackathons_name_key" to table: "hackathons"
DROP INDEX "hackathons_name_key";
-- reverse: create index "hackathon_visibility" to table: "hackathons"
DROP INDEX "hackathon_visibility";
-- reverse: create index "hackathon_starts_at" to table: "hackathons"
DROP INDEX "hackathon_starts_at";
-- reverse: create index "hackathon_ends_at" to table: "hackathons"
DROP INDEX "hackathon_ends_at";
-- reverse: create "hackathons" table
DROP TABLE "hackathons";
-- reverse: create index "answer_question_id_user_id" to table: "answers"
DROP INDEX "answer_question_id_user_id";
-- reverse: create "answers" table
DROP TABLE "answers";
