import java.util.*;

int numNodes = 8;
int[][] adjMatrix;       // 그래프 연결을 나타내는 인접 행렬 (0: 연결 안됨, 1: 연결됨)
PVector[] nodePos;       // 화면에 그릴 노드 좌표
int[] state;             // 0: 미방문, 1: 대기열(큐/스택), 2: 현재 탐색 중, 3: 방문 완료

Queue<Integer> bfsQueue;
Stack<Integer> dfsStack;

String mode = "NONE";
int currentNode = -1;
int stepDelay = 35;      // 탐색 속도 조절 (프레임 단위)

void setup() {
  size(950, 580);
  textAlign(CENTER, CENTER);
  initGraph();
}

// 인접 행렬 및 노드 좌표 초기화
void initGraph() {
  adjMatrix = new int[numNodes][numNodes];
  nodePos = new PVector[numNodes];
  state = new int[numNodes];

  // 노드 화면 좌표 배치 (왼쪽 영역: x 100~480)
  nodePos[0] = new PVector(290, 110);
  nodePos[1] = new PVector(170, 220);
  nodePos[2] = new PVector(410, 220);
  nodePos[3] = new PVector(110, 350);
  nodePos[4] = new PVector(240, 350);
  nodePos[5] = new PVector(340, 350);
  nodePos[6] = new PVector(470, 350);
  nodePos[7] = new PVector(290, 460);

  // 간선 추가 (무방향 그래프)
  addEdge(0, 1);
  addEdge(0, 2);
  addEdge(1, 3);
  addEdge(1, 4);
  addEdge(2, 5);
  addEdge(2, 6);
  addEdge(4, 7);
  addEdge(5, 7);

  resetSearch();
}

// 인접 행렬에 간선 정보 기록
void addEdge(int u, int v) {
  adjMatrix[u][v] = 1;
  adjMatrix[v][u] = 1; // 무방향이므로 대칭 위치도 1로 설정
}

void resetSearch() {
  for (int i = 0; i < numNodes; i++) {
    state[i] = 0;
  }
  bfsQueue = new LinkedList<Integer>();
  dfsStack = new Stack<Integer>();
  currentNode = -1;
  mode = "NONE";
}

void draw() {
  background(30);

  if (frameCount % stepDelay == 0) {
    if (mode.equals("BFS")) stepBFS();
    else if (mode.equals("DFS")) stepDFS();
  }

  drawEdges();
  drawNodes();
  drawMatrix(); // 인접 행렬 시각화
  drawUI();
}

// 인접 행렬을 이용한 BFS 한 단계 실행
void stepBFS() {
  if (currentNode != -1) {
    state[currentNode] = 3; // 이전 노드 방문 완료
  }

  if (!bfsQueue.isEmpty()) {
    currentNode = bfsQueue.poll();
    state[currentNode] = 2; // 현재 탐색 중

    // 인접 행렬의 currentNode 행을 0부터 끝까지 순회
    for (int next = 0; next < numNodes; next++) {
      if (adjMatrix[currentNode][next] == 1 && state[next] == 0) {
        state[next] = 1; // 큐에 추가
        bfsQueue.add(next);
      }
    }
  } else {
    currentNode = -1;
    mode = "DONE (BFS)";
  }
}

// 인접 행렬을 이용한 DFS 한 단계 실행
void stepDFS() {
  if (currentNode != -1) {
    state[currentNode] = 3; // 이전 노드 방문 완료
  }

  if (!dfsStack.isEmpty()) {
    currentNode = dfsStack.pop();
    if (state[currentNode] == 3) {
      stepDFS();
      return;
    }
    state[currentNode] = 2; // 현재 탐색 중

    // 작은 번호부터 방문하기 위해 행렬의 열을 역순으로 확인
    for (int next = numNodes - 1; next >= 0; next--) {
      if (adjMatrix[currentNode][next] == 1 && (state[next] == 0 || state[next] == 1)) {
        state[next] = 1; // 스택에 추가
        dfsStack.push(next);
      }
    }
  } else {
    currentNode = -1;
    mode = "DONE (DFS)";
  }
}

// 그래프 간선 그리기
void drawEdges() {
  strokeWeight(3);
  for (int i = 0; i < numNodes; i++) {
    for (int j = i + 1; j < numNodes; j++) {
      if (adjMatrix[i][j] == 1) {
        if (state[i] >= 2 && state[j] >= 2) stroke(100, 220, 150);
        else stroke(100);
        line(nodePos[i].x, nodePos[i].y, nodePos[j].x, nodePos[j].y);
      }
    }
  }
}

// 그래프 노드 그리기
void drawNodes() {
  strokeWeight(2);
  stroke(255);
  textSize(16);
  for (int i = 0; i < numNodes; i++) {
    fill(getStateColor(state[i]));
    ellipse(nodePos[i].x, nodePos[i].y, 42, 42);
    fill(255);
    text(i, nodePos[i].x, nodePos[i].y);
  }
}

// 오른쪽 영역에 인접 행렬(Adjacency Matrix) 그리기
void drawMatrix() {
  float startX = 580;
  float startY = 150;
  float cellSize = 38;

  textSize(16);
  fill(255);
  text("Adjacency Matrix (adjMatrix[row][col])", startX + (numNodes * cellSize) / 2, startY - 45);

  for (int i = 0; i < numNodes; i++) {
    // 행/열 인덱스 헤더 표시
    fill(i == currentNode ? color(240, 70, 70) : color(180));
    text(i, startX - 20, startY + i * cellSize + cellSize / 2); // 행(Row) 번호
    fill(180);
    text(i, startX + i * cellSize + cellSize / 2, startY - 18); // 열(Col) 번호

    for (int j = 0; j < numNodes; j++) {
      float x = startX + j * cellSize;
      float y = startY + i * cellSize;

      // 셀 배경색 설정
      if (i == currentNode && adjMatrix[i][j] == 1) {
        fill(240, 200, 50, 180); // 현재 탐색 중인 행에서 연결된 칸 강조
      } else if (i == currentNode) {
        fill(240, 70, 70, 80);   // 현재 탐색 중인 행 전체 강조
      } else if (adjMatrix[i][j] == 1) {
        fill(70, 130, 180, 120); // 연결된 간선(1) 표시
      } else {
        fill(45);                // 연결 안됨(0)
      }

      stroke(90);
      strokeWeight(1);
      rect(x, y, cellSize, cellSize);

      // 0 또는 1 텍스트 출력
      fill(adjMatrix[i][j] == 1 ? 255 : 120);
      text(adjMatrix[i][j], x + cellSize / 2, y + cellSize / 2);
    }
  }
}

color getStateColor(int s) {
  if (s == 1) return color(240, 200, 50); // 대기열: 노란색
  if (s == 2) return color(240, 70, 70);  // 현재 노드: 빨간색
  if (s == 3) return color(70, 200, 120); // 방문 완료: 초록색
  return color(80);                       // 미방문: 회색
}

void drawUI() {
  fill(255);
  textAlign(LEFT, TOP);
  textSize(16);
  text("Mode: " + mode, 25, 20);
  text("[B] Start BFS   |   [D] Start DFS   |   [R] Reset", 25, 48);

  // 하단 범례
  textSize(13);
  fill(80); ellipse(35, 535, 14, 14); fill(220); text("Unvisited", 50, 528);
  fill(240, 200, 50); ellipse(135, 535, 14, 14); fill(220); text("In Queue/Stack", 150, 528);
  fill(240, 70, 70); ellipse(265, 535, 14, 14); fill(220); text("Current", 280, 528);
  fill(70, 200, 120); ellipse(345, 535, 14, 14); fill(220); text("Visited", 360, 528);

  textAlign(CENTER, CENTER);
}

void keyPressed() {
  if (key == 'b' || key == 'B') {
    resetSearch();
    mode = "BFS";
    state[0] = 1;
    bfsQueue.add(0);
  } else if (key == 'd' || key == 'D') {
    resetSearch();
    mode = "DFS";
    state[0] = 1;
    dfsStack.push(0);
  } else if (key == 'r' || key == 'R') {
    resetSearch();
  }
}
