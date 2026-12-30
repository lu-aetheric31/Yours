"""Build the fixed route book. Python 3, standard library only."""
from collections import deque
from pathlib import Path
from random import Random
import json

rng = Random(400352)
names = [
    "First light", "Round the bend", "Low tide", "Cold snap", "Loose change",
    "Long weekend", "Nest egg", "The narrows", "Pine needle", "Last ferry",
    "Soft landing", "Gull tracks", "Campfire", "Marmalade", "Fish supper",
    "Way station", "Skipper", "Split decision", "Side street", "Home cooking",
    "Hairline", "Breakaway", "Skipping stones", "Backwater", "High wire",
    "Paper thin", "Thin blue line", "Second thoughts", "Snow globe", "Icebreaker",
    "A pair of stars", "Round trip", "Echo chamber", "Pocket sky", "Double take",
    "Constellation", "Shooting star", "Polar night", "Wish you were here", "The last letter"
]
pars = [3,4,5,6,6,7,8,9,10,11,4,6,7,8,9,10,11,12,13,14,5,7,8,9,10,11,12,13,14,15,5,7,8,9,11,13,14,15,16,18]

def solve(grid, ignore=''):
    width=len(grid[0])
    board=''.join('#'+row+'#' for row in ['#'*width]+grid+['#'*width])
    letters=[i for i,c in enumerate(board) if c=='L']
    cracks=[i for i,c in enumerate(board) if c=='X']
    holes=[i for i,c in enumerate(board) if c=='O']
    q=deque([(board.index('S'),0,0,'','')])
    seen=set()
    while q:
        p,m,b,path,special=q.popleft()
        if (p,m,b) in seen: continue
        seen.add((p,m,b))
        if board[p]=='M' and m==(1<<len(letters))-1:
            return path,special,len(seen)
        for step,k in zip((1,width+2,-1,-width-2),'RDLU'):
            pos,mask,broken,used=p,m,b,special
            while True:
                j=pos+step
                c=board[j]
                if c in '#~' or (c=='X' and broken&(1<<cracks.index(j))): break
                if board[pos]=='X' and ignore!='X':
                    broken|=1<<cracks.index(pos)
                    used+='X'
                pos=j
                if c=='L': mask|=1<<letters.index(j)
                if c=='M': break
                if c=='B' and ignore!='B':
                    used+='B'
                    break
                if c=='O' and ignore!='O':
                    used+='O'
                    pos=holes[1-holes.index(j)]
                    break
            if pos!=p: q.append((pos,mask,broken,path+k,used))
    return '', '', len(seen)

def make(level, par):
    ch,n=divmod(level,10)
    width=7+(n>=3)+(n>=7)
    height=5+(n>=2)+(n>=7)
    best=None
    for attempt in range(7000):
        a=['.']*(width*height)
        for corner in (0,width-1,width*(height-1),len(a)-1):
            if rng.random()<.7: a[corner]='~'
        items='SM'+'L'*(2+(n>=2)+(n>=6))
        if ch==1 or (ch>1 and n>2): items+='B'*(1+(n>=5))
        if ch==2 or (ch==3 and n>=4): items+='X'*(2+(n>=4)+(n>=8))
        if ch==3: items+='OO'
        items+='#'*rng.randint(2,width-1)+'~'*rng.randint(0,5)
        for pos,item in zip(rng.sample([i for i,t in enumerate(a) if t=='.'],len(items)),items): a[pos]=item
        def near(i):
            return [j for j in [i-1,i+1,i-width,i+width] if 0<=j<len(a) and abs(j%width-i%width)<=1 and a[j] not in '#~']
        if min(len(near(i)) for i,t in enumerate(a) if t in 'SM')<2: continue
        reachable={a.index('S')}
        todo=list(reachable)
        while todo:
            for j in near(todo.pop()):
                if j not in reachable:
                    reachable.add(j)
                    todo.append(j)
        if len(reachable)<sum(c not in '#~' for c in a): continue
        grid=[''.join(a[i:i+width]) for i in range(0,len(a),width)]
        moves,used,states=solve(grid)
        if len(moves)!=par or any(s in a and s not in used for s in 'BXO'): continue
        if ch and n==0 and len(solve(grid,' BXO'[ch])[0])==par: continue
        score=sum(len(solve(grid,s)[0])!=par for s in 'BXO' if s in a)*20
        score+=min(states/12,24)+sum(abs(a.index('S')%width-i%width)+abs(a.index('S')//width-i//width) for i,c in enumerate(a) if c=='L')
        if best is None or score>best[0]: best=(score,grid)
        if attempt>150: break
    if not best: raise ValueError(level)
    return best[1]

def main():
    charts=[]
    for i in range(100):
        idx=i if i<40 else 3+(i%6)+10*(i%4)
        target=pars[i] if i<40 else 8+(i*7%6)
        if i==0:
            grid=["~.....M","..#....",".....#L","..#....","S..L..."]
            grid[0]="~M....."
        else: grid=make(idx,target)
        path,_,_=solve(grid)
        assert len(path)==target,(i,grid,path)
        charts.append([names[i] if i<40 else 'Daily post', grid, target])
        print(i,path,flush=True)
    root=Path(__file__).resolve().parents[1]
    (root/'game/routes.gd').write_text('# Compiled by tools/chart_routes.py. First 40 campaign, then 60 daily.\nextends RefCounted\n\nconst BOOK = [\n'+''.join('\t'+json.dumps(c)+',\n' for c in charts)+']\n')
if __name__=='__main__': main()
