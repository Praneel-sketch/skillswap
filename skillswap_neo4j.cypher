// =====================================================================
//  SkillSwap - Skill Exchange Management System
//  DA3 : Implementation in Neo4j (Graph Database)
//  Tested on Neo4j 2026.09 (Cypher 5 and Cypher 25)
//
//  HOW TO RUN
//  1. Open Neo4j Browser (Neo4j Desktop, or AuraDB Free -> Query).
//  2. Run the numbered blocks IN ORDER - later blocks depend on earlier.
//     Paste one block, press Ctrl+Enter (Cmd+Enter on Mac).
//  3. Screenshot every block marked  >>> SNAPSHOT <<<  for the report.
//     "Graph view" snapshots: click the Graph tab on the result.
// =====================================================================


// =====================================================================
//  SECTION 0 : RESET  (only when re-running the whole script)
// =====================================================================

// 0.1  Delete all nodes and relationships
MATCH (n) DETACH DELETE n;


// =====================================================================
//  SECTION 1 : CONSTRAINTS AND INDEXES
//  Replaces PRIMARY KEY / UNIQUE from the DA2 MySQL schema.
// =====================================================================

// 1.1  Uniqueness constraints (each also creates a lookup index)
CREATE CONSTRAINT user_id IF NOT EXISTS FOR (u:User) REQUIRE u.userId IS UNIQUE;
CREATE CONSTRAINT user_email IF NOT EXISTS FOR (u:User) REQUIRE u.email IS UNIQUE;
CREATE CONSTRAINT user_phone IF NOT EXISTS FOR (u:User) REQUIRE u.phone IS UNIQUE;
CREATE CONSTRAINT skill_id IF NOT EXISTS FOR (s:Skill) REQUIRE s.skillId IS UNIQUE;
CREATE CONSTRAINT skill_name IF NOT EXISTS FOR (s:Skill) REQUIRE s.name IS UNIQUE;
CREATE CONSTRAINT category_name IF NOT EXISTS FOR (c:Category) REQUIRE c.name IS UNIQUE;
CREATE CONSTRAINT session_id IF NOT EXISTS FOR (s:Session) REQUIRE s.sessionId IS UNIQUE;

// 1.2  Extra indexes: name lookups, status filter, and full-text skill search
CREATE INDEX user_name IF NOT EXISTS FOR (u:User) ON (u.name);
CREATE INDEX session_status IF NOT EXISTS FOR (s:Session) ON (s.status);
CREATE FULLTEXT INDEX skill_search IF NOT EXISTS FOR (s:Skill) ON EACH [s.name];

// 1.3  >>> SNAPSHOT <<<  List the constraints
SHOW CONSTRAINTS YIELD name, type, labelsOrTypes, properties
RETURN name, type, labelsOrTypes, properties
ORDER BY name;


// =====================================================================
//  SECTION 2 : SAMPLE DATASET
//  DA2 rows are migrated unchanged (users 101-106, skills 201-206,
//  sessions 501-507) and extended to 16 users, 14 skills, 20 sessions.
// =====================================================================

// 2.1  Categories  (was a column of Skill, now its own node)
UNWIND [
  'Technology',
  'Language',
  'Music',
  'Design',
  'Soft Skills',
  'Creative Arts',
  'Business'
] AS name
CREATE (:Category {name: name});

// 2.2  Skills, each linked to its category
UNWIND [
  {id: 201, name: 'Python Programming', category: 'Technology'},
  {id: 202, name: 'French Language',    category: 'Language'},
  {id: 203, name: 'Guitar',             category: 'Music'},
  {id: 204, name: 'Graphic Design',     category: 'Design'},
  {id: 205, name: 'Public Speaking',    category: 'Soft Skills'},
  {id: 206, name: 'Photography',        category: 'Creative Arts'},
  {id: 207, name: 'Data Science',       category: 'Technology'},
  {id: 208, name: 'Spanish Language',   category: 'Language'},
  {id: 209, name: 'UI/UX Design',       category: 'Design'},
  {id: 210, name: 'Video Editing',      category: 'Creative Arts'},
  {id: 211, name: 'Piano',              category: 'Music'},
  {id: 212, name: 'Java Programming',   category: 'Technology'},
  {id: 213, name: 'Interview Skills',   category: 'Soft Skills'},
  {id: 214, name: 'Digital Marketing',  category: 'Business'}
] AS row
MATCH (c:Category {name: row.category})
CREATE (:Skill {skillId: row.id, name: row.name})-[:BELONGS_TO]->(c);

// 2.3  Users
UNWIND [
  {id: 101, name: 'Praneel Sharma',    email: 'praneel@vitstudent.ac.in', phone: '9876543210'},
  {id: 102, name: 'Ananya Iyer',       email: 'ananya@vitstudent.ac.in',  phone: '9876543211'},
  {id: 103, name: 'Rohan Mehta',       email: 'rohan@vitstudent.ac.in',   phone: '9876543212'},
  {id: 104, name: 'Fatima Khan',       email: 'fatima@vitstudent.ac.in',  phone: '9876543213'},
  {id: 105, name: 'Karthik Rajan',     email: 'karthik@vitstudent.ac.in', phone: '9876543214'},
  {id: 106, name: 'Sneha Nair',        email: 'sneha@vitstudent.ac.in',   phone: '9876543215'},
  {id: 107, name: 'Arjun Reddy',       email: 'arjun@vitstudent.ac.in',   phone: '9876543216'},
  {id: 108, name: 'Meera Krishnan',    email: 'meera@vitstudent.ac.in',   phone: '9876543217'},
  {id: 109, name: 'Vikram Singh',      email: 'vikram@vitstudent.ac.in',  phone: '9876543218'},
  {id: 110, name: 'Divya Menon',       email: 'divya@vitstudent.ac.in',   phone: '9876543219'},
  {id: 111, name: 'Aditya Kumar',      email: 'aditya@vitstudent.ac.in',  phone: '9876543220'},
  {id: 112, name: 'Priya Natarajan',   email: 'priya@vitstudent.ac.in',   phone: '9876543221'},
  {id: 113, name: 'Rahul Verma',       email: 'rahul@vitstudent.ac.in',   phone: '9876543222'},
  {id: 114, name: 'Kavya Subramanian', email: 'kavya@vitstudent.ac.in',   phone: '9876543223'},
  {id: 115, name: 'Nikhil Joshi',      email: 'nikhil@vitstudent.ac.in',  phone: '9876543224'},
  {id: 116, name: 'Isha Patel',        email: 'isha@vitstudent.ac.in',    phone: '9876543225'}
] AS row
CREATE (:User {userId: row.id, name: row.name, email: row.email, phone: row.phone});

// 2.4  OFFERS relationships  (was table SkillOffer)  [userId, skillId, experienceLevel]
UNWIND [
  [101, 201, 'Advanced'],
  [102, 202, 'Expert'],
  [103, 203, 'Intermediate'],
  [104, 204, 'Advanced'],
  [105, 205, 'Expert'],
  [106, 206, 'Intermediate'],
  [101, 205, 'Intermediate'],
  [107, 207, 'Advanced'],
  [108, 208, 'Expert'],
  [109, 209, 'Advanced'],
  [110, 211, 'Expert'],
  [110, 210, 'Intermediate'],
  [111, 212, 'Expert'],
  [112, 214, 'Advanced'],
  [112, 213, 'Expert'],
  [113, 201, 'Intermediate'],
  [114, 210, 'Advanced'],
  [114, 202, 'Intermediate'],
  [115, 203, 'Advanced'],
  [116, 206, 'Expert'],
  [116, 204, 'Intermediate']
] AS row
MATCH (u:User {userId: row[0]}), (s:Skill {skillId: row[1]})
CREATE (u)-[:OFFERS {experienceLevel: row[2]}]->(s);

// 2.5  WANTS_TO_LEARN relationships  (was table SkillRequest)  [userId, skillId, preferredLevel]
UNWIND [
  [102, 201, 'Advanced'],
  [101, 202, 'Expert'],
  [104, 203, 'Beginner'],
  [103, 204, 'Intermediate'],
  [106, 205, 'Advanced'],
  [105, 206, 'Beginner'],
  [102, 206, 'Intermediate'],
  [107, 208, 'Intermediate'],
  [108, 209, 'Beginner'],
  [109, 207, 'Intermediate'],
  [110, 212, 'Intermediate'],
  [110, 202, 'Beginner'],
  [110, 207, 'Beginner'],
  [111, 211, 'Beginner'],
  [112, 201, 'Beginner'],
  [112, 207, 'Beginner'],
  [113, 214, 'Intermediate'],
  [114, 206, 'Intermediate'],
  [114, 205, 'Beginner'],
  [115, 210, 'Beginner'],
  [115, 213, 'Intermediate'],
  [116, 202, 'Beginner'],
  [116, 207, 'Intermediate']
] AS row
MATCH (u:User {userId: row[0]}), (s:Skill {skillId: row[1]})
CREATE (u)-[:WANTS_TO_LEARN {preferredLevel: row[2]}]->(s);

// 2.6  Sessions (Schedule's start/end times folded in) + TEACHES, LEARNS, COVERS
UNWIND [
  {id: 501, teacher: 101, learner: 102, skill: 201, date: '2026-08-04', starts: '10:00', ends: '11:30', status: 'Completed'},
  {id: 502, teacher: 102, learner: 101, skill: 202, date: '2026-08-05', starts: '15:00', ends: '16:00', status: 'Completed'},
  {id: 503, teacher: 103, learner: 104, skill: 203, date: '2026-08-07', starts: '18:30', ends: '20:00', status: 'Completed'},
  {id: 504, teacher: 104, learner: 103, skill: 204, date: '2026-08-10', starts: '11:00', ends: '12:30', status: 'Completed'},
  {id: 505, teacher: 105, learner: 106, skill: 205, date: '2026-08-20', starts: '16:00', ends: '17:30', status: 'Scheduled'},
  {id: 506, teacher: 106, learner: 105, skill: 206, date: '2026-08-22', starts: '09:00', ends: '10:30', status: 'Scheduled'},
  {id: 507, teacher: 106, learner: 102, skill: 206, date: '2026-08-12', starts: '14:00', ends: '15:00', status: 'Cancelled'},
  {id: 508, teacher: 102, learner: 116, skill: 202, date: '2026-09-02', starts: '17:00', ends: '18:00', status: 'Completed'},
  {id: 509, teacher: 116, learner: 114, skill: 206, date: '2026-09-06', starts: '10:00', ends: '12:00', status: 'Completed'},
  {id: 510, teacher: 114, learner: 115, skill: 210, date: '2026-09-13', starts: '14:00', ends: '15:30', status: 'Completed'},
  {id: 511, teacher: 107, learner: 109, skill: 207, date: '2026-09-09', starts: '18:00', ends: '19:30', status: 'Completed'},
  {id: 512, teacher: 109, learner: 108, skill: 209, date: '2026-09-16', starts: '16:00', ends: '17:00', status: 'Completed'},
  {id: 513, teacher: 108, learner: 107, skill: 208, date: '2026-11-07', starts: '11:00', ends: '12:00', status: 'Scheduled'},
  {id: 514, teacher: 111, learner: 110, skill: 212, date: '2026-09-20', starts: '15:00', ends: '16:30', status: 'Completed'},
  {id: 515, teacher: 110, learner: 111, skill: 211, date: '2026-11-08', starts: '17:00', ends: '18:00', status: 'Scheduled'},
  {id: 516, teacher: 113, learner: 112, skill: 201, date: '2026-09-24', starts: '19:00', ends: '20:30', status: 'Completed'},
  {id: 517, teacher: 112, learner: 113, skill: 214, date: '2026-10-03', starts: '18:00', ends: '19:00', status: 'Cancelled'},
  {id: 518, teacher: 105, learner: 114, skill: 205, date: '2026-09-27', starts: '16:00', ends: '17:30', status: 'Completed'},
  {id: 519, teacher: 101, learner: 112, skill: 201, date: '2026-10-04', starts: '10:00', ends: '11:00', status: 'Completed'},
  {id: 520, teacher: 116, learner: 102, skill: 206, date: '2026-10-06', starts: '15:30', ends: '17:00', status: 'Completed'}
] AS row
MATCH (t:User {userId: row.teacher}), (l:User {userId: row.learner}), (k:Skill {skillId: row.skill})
CREATE (s:Session {sessionId: row.id, date: date(row.date),
                   startTime: localtime(row.starts), endTime: localtime(row.ends),
                   status: row.status})
CREATE (t)-[:TEACHES]->(s)
CREATE (l)-[:LEARNS]->(s)
CREATE (s)-[:COVERS]->(k);

// 2.7  Reviews: the learner of each session REVIEWED it  (was table Review)
UNWIND [
  {session: 501, rating: 5, comment: 'Explained loops and recursion very clearly. Highly recommended.'},
  {session: 502, rating: 4, comment: 'Good pace, though the grammar drills needed more time.'},
  {session: 503, rating: 5, comment: 'Patient teacher, started right from how to hold the guitar.'},
  {session: 504, rating: 3, comment: 'Useful session but a little rushed towards the end.'},
  {session: 508, rating: 4, comment: 'Pronunciation finally clicked. Wanted more speaking practice.'},
  {session: 509, rating: 5, comment: 'Great tips on composition and natural light.'},
  {session: 510, rating: 5, comment: 'Clear walkthrough of cuts, transitions and colour grading.'},
  {session: 511, rating: 4, comment: 'Solid intro to pandas. Would like more practice problems.'},
  {session: 512, rating: 5, comment: 'Excellent wireframing session with real examples.'},
  {session: 514, rating: 4, comment: 'Cleared up OOP concepts with good analogies.'},
  {session: 516, rating: 3, comment: 'Covered the basics but felt a bit unstructured.'},
  {session: 518, rating: 5, comment: 'Very practical tips for handling stage fright.'},
  {session: 519, rating: 4, comment: 'Well structured, with good exercises on functions.'},
  {session: 520, rating: 5, comment: 'Learnt manual mode and framing in one session.'}
] AS row
MATCH (learner:User)-[:LEARNS]->(s:Session {sessionId: row.session})
CREATE (learner)-[:REVIEWED {rating: row.rating, comment: row.comment}]->(s);


// =====================================================================
//  SECTION 3 : VERIFY THE DATASET
// =====================================================================

// 3.1  >>> SNAPSHOT <<<  Node count per label
MATCH (n)
RETURN labels(n)[0] AS label, count(*) AS nodes
ORDER BY nodes DESC;

// 3.2  >>> SNAPSHOT <<<  Relationship count per type
MATCH ()-[r]->()
RETURN type(r) AS relationship, count(*) AS total
ORDER BY total DESC, relationship;

// 3.3  Integrity check: every session's teacher offers the skill and its
//      learner wants it. Neo4j has no foreign keys, so business rules like
//      this are verified with a query.  Expected result: no rows.
MATCH (t:User)-[:TEACHES]->(s:Session)-[:COVERS]->(k:Skill), (l:User)-[:LEARNS]->(s)
WHERE NOT EXISTS { (t)-[:OFFERS]->(k) } OR NOT EXISTS { (l)-[:WANTS_TO_LEARN]->(k) }
RETURN s.sessionId AS invalidSession;

// 3.4  >>> SNAPSHOT <<<  (Graph view)  The whole database
MATCH (n) RETURN n;

// 3.5  >>> SNAPSHOT <<<  (Graph view)  The skill marketplace: who offers / wants what
MATCH p = (:User)-[:OFFERS|WANTS_TO_LEARN]->(:Skill)-[:BELONGS_TO]->(:Category)
RETURN p;


// =====================================================================
//  SECTION 4 : CORE OPERATIONS (CRUD)
// =====================================================================

// 4.1  CREATE  - register a new member with one offer and one request
MATCH (guitar:Skill {name: 'Guitar'}), (python:Skill {name: 'Python Programming'})
CREATE (u:User {userId: 117, name: 'Sanjay Kumar', email: 'sanjay@vitstudent.ac.in', phone: '9876543226'})
CREATE (u)-[:OFFERS {experienceLevel: 'Advanced'}]->(guitar)
CREATE (u)-[:WANTS_TO_LEARN {preferredLevel: 'Beginner'}]->(python)
RETURN u.userId AS userId, u.name AS name, u.email AS email;

// 4.2  >>> SNAPSHOT <<<  Constraint check - this MUST fail (duplicate email)
CREATE (:User {userId: 118, name: 'Duplicate Test', email: 'praneel@vitstudent.ac.in', phone: '9000000000'});

// 4.3  >>> SNAPSHOT <<<  READ - a member's profile in one query
MATCH (u:User {name: 'Praneel Sharma'})
RETURN u.name AS name, u.email AS email,
       [(u)-[o:OFFERS]->(s) | s.name + ' (' + o.experienceLevel + ')'] AS teaches,
       [(u)-[w:WANTS_TO_LEARN]->(s) | s.name + ' (' + w.preferredLevel + ')'] AS wantsToLearn;

// 4.4  >>> SNAPSHOT <<<  (Graph view)  READ - everything directly connected to Praneel
MATCH p = (:User {name: 'Praneel Sharma'})-[]-()
RETURN p;

// 4.5  >>> SNAPSHOT <<<  UPDATE - the August sessions have taken place
MATCH (s:Session)
WHERE s.status = 'Scheduled' AND s.date < date('2026-10-01')
SET s.status = 'Completed'
RETURN s.sessionId AS session, s.date AS date, s.status AS newStatus
ORDER BY session;

// 4.6  CREATE - learners review the sessions that were just completed
UNWIND [
  {session: 505, rating: 4, comment: 'Helpful feedback on voice modulation and pacing.'},
  {session: 506, rating: 5, comment: 'Hands-on photo walk around campus. Loved it.'}
] AS row
MATCH (learner:User)-[:LEARNS]->(s:Session {sessionId: row.session})
CREATE (learner)-[r:REVIEWED {rating: row.rating, comment: row.comment}]->(s)
RETURN learner.name AS reviewer, s.sessionId AS session, r.rating AS rating;

// 4.7  >>> SNAPSHOT <<<  READ - timetable of upcoming sessions
MATCH (t:User)-[:TEACHES]->(s:Session {status: 'Scheduled'})<-[:LEARNS]-(l:User),
      (s)-[:COVERS]->(k:Skill)
RETURN s.sessionId AS session, s.date AS date, s.startTime AS starts, s.endTime AS ends,
       k.name AS skill, t.name AS teacher, l.name AS learner
ORDER BY date, starts;

// 4.8  UPDATE (flexible schema) - a list-valued property on one node only.
//      In SQL this multi-valued attribute would need a new table to stay in 1NF.
MATCH (u:User {name: 'Praneel Sharma'})
SET u.availability = ['Saturday', 'Sunday']
RETURN u.name AS name, u.availability AS availability;

// 4.9  >>> SNAPSHOT <<<  UPDATE (flexible schema) - add a second label to top-rated teachers
MATCH (t:User)-[:TEACHES]->(:Session)<-[r:REVIEWED]-(:User)
WITH t, avg(r.rating) AS avgRating, count(r) AS reviews
WHERE reviews >= 2 AND avgRating >= 4.5
SET t:TopMentor
RETURN t.name AS mentor, labels(t) AS labels, round(avgRating, 2) AS avgRating, reviews
ORDER BY avgRating DESC, mentor;

// 4.10  DELETE - remove one relationship (Sanjay withdraws his Python request)
MATCH (:User {userId: 117})-[w:WANTS_TO_LEARN]->(:Skill {name: 'Python Programming'})
DELETE w
RETURN count(w) AS requestsDeleted;

// 4.11  >>> SNAPSHOT <<<  DELETE - remove a member and all their relationships at once
MATCH (u:User {userId: 117})
WITH u, u.name AS name
DETACH DELETE u
RETURN name AS deletedMember;


// =====================================================================
//  SECTION 5 : GRAPH-SPECIFIC QUERIES
// =====================================================================

// 5.1  >>> SNAPSHOT <<<  Who can teach me what I want, at the level I need?
WITH {Beginner: 1, Intermediate: 2, Advanced: 3, Expert: 4} AS rank
MATCH (me:User {name: 'Praneel Sharma'})-[w:WANTS_TO_LEARN]->(s:Skill)<-[o:OFFERS]-(teacher:User)
RETURN s.name AS skill, w.preferredLevel AS levelNeeded,
       teacher.name AS teacher, o.experienceLevel AS teacherLevel,
       rank[o.experienceLevel] >= rank[w.preferredLevel] AS suitable
ORDER BY suitable DESC, teacher;

// 5.2  >>> SNAPSHOT <<<  Build the match graph: a CAN_TEACH relationship wherever
//      someone offers a skill another member wants, at a sufficient level
WITH {Beginner: 1, Intermediate: 2, Advanced: 3, Expert: 4} AS rank
MATCH (t:User)-[o:OFFERS]->(s:Skill)<-[w:WANTS_TO_LEARN]-(l:User)
WHERE t <> l AND rank[o.experienceLevel] >= rank[w.preferredLevel]
MERGE (t)-[c:CAN_TEACH {skill: s.name}]->(l)
RETURN count(c) AS matchEdges;

// 5.3  >>> SNAPSHOT <<<  Two-way swaps: A can teach B and B can teach A
MATCH (a:User)-[x:CAN_TEACH]->(b:User)-[y:CAN_TEACH]->(a)
WHERE a.userId < b.userId
RETURN a.name AS userA, x.skill AS aTeachesB, b.name AS userB, y.skill AS bTeachesA
ORDER BY userA;

// 5.4  >>> SNAPSHOT <<<  Three-way exchange rings: A teaches B, B teaches C, C teaches A
MATCH (a:User)-[x:CAN_TEACH]->(b:User)-[y:CAN_TEACH]->(c:User)-[z:CAN_TEACH]->(a)
WHERE a.userId < b.userId AND a.userId < c.userId
RETURN a.name + ' -> ' + b.name + ' -> ' + c.name + ' -> ' + a.name AS exchangeRing,
       [x.skill, y.skill, z.skill] AS skillsExchanged;

// 5.5  >>> SNAPSHOT <<<  (Graph view)  The same rings, drawn
MATCH p = (a:User)-[:CAN_TEACH]->(b:User)-[:CAN_TEACH]->(c:User)-[:CAN_TEACH]->(a)
WHERE a.userId < b.userId AND a.userId < c.userId
RETURN p;

// 5.6  >>> SNAPSHOT <<<  Recommendations: members who want what I want also want...
MATCH (me:User {name: 'Praneel Sharma'})-[:WANTS_TO_LEARN]->(:Skill)<-[:WANTS_TO_LEARN]-(peer:User),
      (peer)-[:WANTS_TO_LEARN]->(rec:Skill)
WHERE NOT EXISTS { (me)-[:WANTS_TO_LEARN|OFFERS]->(rec) }
RETURN rec.name AS recommendedSkill, count(DISTINCT peer) AS similarLearners,
       collect(DISTINCT peer.name) AS becauseTheyAlsoWantIt
ORDER BY similarLearners DESC, recommendedSkill;

// 5.7  Derive MENTORED relationships (teacher -> learner) from completed sessions
MATCH (t:User)-[:TEACHES]->(s:Session {status: 'Completed'})<-[:LEARNS]-(l:User),
      (s)-[:COVERS]->(k:Skill)
WITH t, l, collect(k.name) AS skills, count(s) AS sessions
MERGE (t)-[m:MENTORED]->(l)
SET m.skills = skills, m.sessions = sessions
RETURN count(m) AS mentorEdges;

// 5.8  >>> SNAPSHOT <<<  Knowledge reach: everyone who learned from Praneel,
//      directly or through a chain of up to 4 teachers (variable-length path)
MATCH path = (p:User {name: 'Praneel Sharma'})-[:MENTORED*1..4]->(x:User)
WHERE x <> p
RETURN x.name AS reachedMember, min(length(path)) AS hops
ORDER BY hops, reachedMember;

// 5.9  >>> SNAPSHOT <<<  (Graph view)  The same chains, drawn
MATCH path = (:User {name: 'Praneel Sharma'})-[:MENTORED*1..4]->(:User)
RETURN path;

// 5.10  >>> SNAPSHOT <<<  Shortest chain of teaching links between two members
MATCH (a:User {name: 'Praneel Sharma'}), (b:User {name: 'Meera Krishnan'})
MATCH path = shortestPath((a)-[:CAN_TEACH*..6]-(b))
RETURN [n IN nodes(path) | n.name] AS chain,
       [r IN relationships(path) | r.skill] AS linkedBy,
       length(path) AS degreesOfSeparation;

// 5.11  >>> SNAPSHOT <<<  Supply vs demand: skills with more learners than teachers
MATCH (s:Skill)-[:BELONGS_TO]->(c:Category)
WITH s, c,
     COUNT { (s)<-[:WANTS_TO_LEARN]-(:User) } AS learners,
     COUNT { (s)<-[:OFFERS]-(:User) } AS teachers
WHERE learners > teachers
RETURN s.name AS skill, c.name AS category, learners, teachers, learners - teachers AS shortage
ORDER BY shortage DESC, skill;

// 5.12  >>> SNAPSHOT <<<  Teacher leaderboard: hours taught (temporal functions) and rating
MATCH (t:User)-[:TEACHES]->(s:Session {status: 'Completed'})
OPTIONAL MATCH (:User)-[r:REVIEWED]->(s)
WITH t, count(s) AS sessions,
     sum(duration.between(s.startTime, s.endTime).minutes) AS minutes,
     avg(r.rating) AS avgRating
RETURN t.name AS teacher, sessions, round(minutes / 60.0, 1) AS hoursTaught,
       round(avgRating, 2) AS avgRating
ORDER BY hoursTaught DESC, avgRating DESC, teacher
LIMIT 5;

// 5.13  >>> SNAPSHOT <<<  Typo-tolerant skill search (full-text index, fuzzy match)
CALL db.index.fulltext.queryNodes('skill_search', 'desgin~') YIELD node, score
RETURN node.name AS skill, round(score, 3) AS relevance;


// =====================================================================
//  SECTION 6 : COMPARISON WITH SQL  (report Section 7)
//  These read OFFERS / WANTS_TO_LEARN directly (no CAN_TEACH, no levels)
//  so they answer exactly the same question as the SQL versions.
// =====================================================================

// 6.1  >>> SNAPSHOT <<<  Two-way swaps straight from OFFERS / WANTS_TO_LEARN.
//      Same question as the 7-join SQL query in the report.
MATCH (a:User)-[:OFFERS]->(s1:Skill)<-[:WANTS_TO_LEARN]-(b:User),
      (b)-[:OFFERS]->(s2:Skill)<-[:WANTS_TO_LEARN]-(a)
WHERE a.userId < b.userId
RETURN a.name AS userA, s1.name AS aTeaches, b.name AS userB, s2.name AS bTeaches
ORDER BY userA, userB;

// 6.2  >>> SNAPSHOT <<<  Three-way rings straight from OFFERS / WANTS_TO_LEARN.
//      SQL needs 8 joins for this. Ignoring levels finds 4 rings; the
//      level-aware version (5.4) correctly keeps only 2.
MATCH (a:User)-[:OFFERS]->(:Skill)<-[:WANTS_TO_LEARN]-(b:User),
      (b)-[:OFFERS]->(:Skill)<-[:WANTS_TO_LEARN]-(c:User),
      (c)-[:OFFERS]->(:Skill)<-[:WANTS_TO_LEARN]-(a)
WHERE a.userId < b.userId AND a.userId < c.userId AND b <> c
RETURN a.name AS memberA, b.name AS memberB, c.name AS memberC
ORDER BY memberA, memberB, memberC;

// 6.3  >>> SNAPSHOT <<<  Execution plan with actual work done (db hits)
PROFILE
MATCH (a:User)-[:OFFERS]->(s1:Skill)<-[:WANTS_TO_LEARN]-(b:User),
      (b)-[:OFFERS]->(s2:Skill)<-[:WANTS_TO_LEARN]-(a)
WHERE a.userId < b.userId
RETURN a.name AS userA, s1.name AS aTeaches, b.name AS userB, s2.name AS bTeaches;
