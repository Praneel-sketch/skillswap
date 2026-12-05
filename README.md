# SkillSwap: Skill Exchange Management System

A database for a platform where people offer to teach the skills they know, ask to learn the skills they want, and get matched. Database Systems course project, VIT Chennai, 2026.

## Files

| File | What it is |
| --- | --- |
| `skillswap_database.sql` | MySQL version: 7 tables normalised to BCNF (User, Skill, SkillOffer, SkillRequest, Session, Review, Schedule), with sample data, sample queries and constraint checks |
| `skillswap_neo4j.cypher` | Neo4j version: a graph with 4 node types (User, Skill, Category, Session) and 7 relationship types, in 51 Cypher statements |

## Why a graph

Matching learners to teachers, finding mutual swaps (A teaches B while B teaches A), three-way swap cycles and skill recommendations each take a chain of joins in SQL. In Cypher, each one is a single pattern. The scripts also derive two extra relationships from the data: `CAN_TEACH` (the match graph) and `MENTORED` (teacher-to-learner chains from completed sessions).

## Run it

- **MySQL:** run `skillswap_database.sql` top to bottom in MySQL Workbench or the `mysql` command line.
- **Neo4j:** open Neo4j Browser (Neo4j Desktop or AuraDB Free) and run the numbered blocks of `skillswap_neo4j.cypher` in order.

All names, emails and phone numbers in the sample data are made up.
