# Aether Sri

**Firebase Cost & Sharding Strategy:**
To avoid a massive 'Read' cost bill when 10,000 players are chatting at once, I would implement a batched polling approach rather than assigning individual real-time listeners to every single message. Clients would only query Firebase periodically to read a single aggregated document containing a bounded array of recent messages, preventing read-amplification. Furthermore, I would shift the high-frequency chat traffic to the Firebase Realtime Database instead of Firestore, as it charges by bandwidth rather than by individual document reads.

## Overview
Project Aether is a scalable multiplayer chat architecture designed to handle 10,000+ concurrent players while minimizing Firebase read costs and maintaining real-time responsiveness.

The system focuses on:
- Reducing Firestore read operations
- Efficient real-time message synchronization
- Scalable chat distribution
- Local client-side caching
- Cost-optimized backend architecture

---

## Problem Statement

Traditional Firestore real-time listeners become extremely expensive at scale because every message update can trigger thousands of document reads across connected clients.

For large multiplayer environments, this creates:
- Massive Firebase billing costs
- Excessive read amplification
- Bandwidth inefficiencies
- Poor scalability

---

## Solution Architecture

### Core Optimizations

#### 1. Polling Instead of Massive Real-Time Listeners
Clients periodically fetch batched updates instead of maintaining thousands of live listeners.

Benefits:
- Predictable read costs
- Reduced listener overhead
- Better scalability

---

#### 2. Aggregated Message Documents
Instead of storing every message as a separate document read:

```json
{
  "roomId": "alpha",
  "messages": [
    {
      "user": "player1",
      "text": "hello",
      "timestamp": 171234567
    }
  ]
}