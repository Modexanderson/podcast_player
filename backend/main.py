import sqlite3
from typing import List, Optional, Dict, Any
from ariadne import QueryType, MutationType, make_executable_schema
from ariadne.asgi import GraphQL
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import uvicorn


DB_PATH = "podcast_player.db"


def init_database():
    """Initialize SQLite database with sample data"""
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    
   
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS episodes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            played BOOLEAN DEFAULT FALSE
        )
    """)
    
    
    cursor.execute("SELECT COUNT(*) FROM episodes")
    if cursor.fetchone()[0] == 0:
        sample_episodes = [
            ("The Future of AI", "Exploring the latest developments in artificial intelligence and machine learning.", False),
            ("Sustainable Tech", "How technology can help solve climate change challenges.", False),
            ("Remote Work Revolution", "The changing landscape of work and digital collaboration.", True),
            ("Quantum Computing Basics", "An introduction to quantum computing for everyday developers.", False),
            ("Open Source Philosophy", "Why open source software drives innovation in the tech industry.", False),
        ]
        
        cursor.executemany(
            "INSERT INTO episodes (title, description, played) VALUES (?, ?, ?)",
            sample_episodes
        )
    
    conn.commit()
    conn.close()


type_defs = """
    type Episode {
        id: Int!
        title: String!
        description: String!
        played: Boolean!
    }

    type Query {
        getEpisodes: [Episode!]!
    }

    type Mutation {
        markEpisodePlayed(episodeId: Int!): Episode
    }
"""

class EpisodeRepository:
    @staticmethod
    def get_all_episodes() -> List[Dict[str, Any]]:
        """Fetch all episodes from database"""
        conn = sqlite3.connect(DB_PATH)
        cursor = conn.cursor()
        cursor.execute("SELECT id, title, description, played FROM episodes ORDER BY id")
        rows = cursor.fetchall()
        conn.close()
        
        return [
            {
                "id": row[0],
                "title": row[1], 
                "description": row[2],
                "played": bool(row[3])
            }
            for row in rows
        ]
    
    @staticmethod
    def mark_episode_played(episode_id: int) -> Optional[Dict[str, Any]]:
        """Mark an episode as played"""
        conn = sqlite3.connect(DB_PATH)
        cursor = conn.cursor()
        
        
        cursor.execute(
            "UPDATE episodes SET played = 1 WHERE id = ?",
            (episode_id,)
        )
        
        if cursor.rowcount == 0:
            conn.close()
            return None
        
        
        cursor.execute(
            "SELECT id, title, description, played FROM episodes WHERE id = ?",
            (episode_id,)
        )
        row = cursor.fetchone()
        conn.close()
        
        if row:
            return {
                "id": row[0],
                "title": row[1],
                "description": row[2], 
                "played": bool(row[3])
            }
        return None


query = QueryType()
mutation = MutationType()


@query.field("getEpisodes")
def resolve_get_episodes(*_) -> List[Dict[str, Any]]:
    """Get all podcast episodes with their play status"""
    return EpisodeRepository.get_all_episodes()


@mutation.field("markEpisodePlayed")
def resolve_mark_episode_played(*_, episodeId: int) -> Optional[Dict[str, Any]]:
    """Mark an episode as played"""
    return EpisodeRepository.mark_episode_played(episodeId)


schema = make_executable_schema(type_defs, query, mutation)

app = FastAPI(
    title="Podcast Player API",
    description="A simple GraphQL API for managing podcast episodes",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


graphql_app = GraphQL(schema)
app.mount("/graphql", graphql_app)


@app.get("/")
def root():
    """Health check endpoint"""
    return {"message": "Podcast Player API is running!", "graphql_endpoint": "/graphql"}


@app.on_event("startup")
def startup_event():
    """Initialize database on startup"""
    init_database()


if __name__ == "__main__":
    # Initialize database
    init_database()
    
    # Run the server
    uvicorn.run(
        "main:app", 
        host="0.0.0.0", 
        port=8000, 
        reload=True
    )