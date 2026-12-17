CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE rule_items (
  id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  chapter_no smallint NULL CHECK (chapter_no BETWEEN 1 AND 6),
  item_no text NULL UNIQUE,
  citation_label text NOT NULL,
  body text NOT NULL,
  embedding vector(1024) NOT NULL,
  embedding_model text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT rule_items_chapter_item_pair
    CHECK ((chapter_no IS NULL) = (item_no IS NULL))
);

CREATE TABLE usage_counters (
  year_month char(7) PRIMARY KEY CHECK (year_month ~ '^[0-9]{4}-(0[1-9]|1[0-2])$'),
  question_count integer NOT NULL DEFAULT 0 CHECK (question_count >= 0),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE eval_questions (
  question_no smallint PRIMARY KEY CHECK (question_no > 0),
  question text NOT NULL,
  expected_answer text NOT NULL,
  question_type text NOT NULL
    CHECK (question_type IN ('そのまま', '言い換え', '資料にない', '用語')),
  expected_answer_type text NOT NULL
    CHECK (expected_answer_type IN ('A', 'B_IT', 'B_OTHER', 'C')),
  expected_item_codes text[] NOT NULL DEFAULT '{}'
);

CREATE TABLE eval_runs (
  id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  run_at timestamptz NOT NULL DEFAULT now(),
  change_note text NOT NULL,
  llm_model text NOT NULL,
  question_total smallint NULL CHECK (question_total > 0),
  correct_count smallint NULL CHECK (correct_count >= 0),
  accuracy numeric(5,4) NULL CHECK (accuracy BETWEEN 0 AND 1),
  memo text NULL,
  CONSTRAINT eval_runs_correct_le_total
    CHECK (correct_count <= question_total)

);

CREATE TABLE eval_results (
  run_id integer NOT NULL REFERENCES eval_runs (id) ON DELETE CASCADE,
  question_no smallint NOT NULL REFERENCES eval_questions (question_no),
  bot_answer text NOT NULL,
  answer_type text NOT NULL
    CHECK (answer_type IN ('A', 'B_IT', 'B_OTHER', 'C', 'ERROR')),
  cited_item_codes text[] NOT NULL DEFAULT '{}',
  judgement char(1) NOT NULL CHECK (judgement IN ('○', '△', '×')),
  PRIMARY KEY (run_id, question_no)
);
