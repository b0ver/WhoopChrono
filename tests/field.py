"""Compare independently labelled video and one complete web CSV in elapsed milliseconds."""
import csv,sys
def score(marks,hits,tolerance):
    gates=[t for t,k in marks if k=='gate']
    side=[t for t,k in marks if k=='side']
    assert len(marks)==len(gates)+len(side) and gates
    assert all(b-a>2*tolerance for a,b in zip(sorted(t for t,k in marks),sorted(t for t,k in marks)[1:])), 'ambiguous windows'
    left=list(hits);delta=[]
    for g in gates:
        if left:
            x=min(left,key=lambda t:abs(t-g))
            if abs(x-g)<=tolerance:delta.append(x-g);left.remove(x)
    false=sum(any(abs(t-s)<=tolerance for s in side) for t in left)
    return dict(correct=len(delta),gates=len(gates),side=len(side),side_hits=false,extra=len(left),errors_ms=delta,passed=len(gates)>=30 and len(side)>=20 and len(delta)==len(gates) and not left)
if __name__=='__main__':
    if len(sys.argv)==1:
        marks=[(i*1000,'gate' if i<30 else 'side') for i in range(50)]
        hits=[i*1000+10 for i in range(30)]
        assert score(marks,hits,120)['passed']
        assert not score(marks,hits+[30000],120)['passed']
        assert not score(marks,hits[:-1]+[10],120)['passed']
        print('synthetic checks passed')
    else:
        marks=[(int(x['elapsed_ms']),x['kind']) for x in csv.DictReader(open(sys.argv[1]))]
        rows=list(csv.DictReader(open(sys.argv[2])))
        assert rows and len(rows)==int(rows[0]['total']) and rows[0]['kind']=='hole_shot'
        print(score(marks,[int(x['elapsed_ms']) for x in rows],int(sys.argv[3])))
