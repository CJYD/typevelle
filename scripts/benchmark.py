"""Explicit disposable-lab benchmark. Writes new timelines only."""
import argparse
import json
from time import perf_counter
from uuid import uuid4
from typevelle.animation import Composition, Stage
from typevelle.demo import LOCAL
from typevelle.fusion import compile_motion, require, verify_motion
from typevelle.jobs import Batch, Journal, guard, inventory
from typevelle.probe import connect


def benchmark(count, width):
    binding=json.loads((LOCAL/"lab.json").read_text())
    app=connect()
    manager=app.GetProjectManager()
    project=manager.GetCurrentProject()
    require(project.GetUniqueId()==binding["project"] and not project.IsRenderingInProgress()
            and manager.GetCurrentProjectLibrary()["ProjectLibraryType"]=="Local", "Lab only")
    pool=project.GetMediaPool()
    source,=[x for x in pool.GetRootFolder().GetClipList() if x.GetUniqueId()==binding["source"]]
    require(app.OpenPage("edit") and manager.GetCurrentProject().GetUniqueId()==binding["project"],"Target")
    t=pool.CreateEmptyTimeline(f"TYPEVELLE — {width} {count} titles "+uuid4().hex[:4])
    ids=binding["project"],t.GetUniqueId()
    guard(manager,ids)
    height=width*9//16
    t.SetSettings(dict(useCustomSettings="1",timelineResolutionWidth=str(width),timelineResolutionHeight=str(height)))
    require((int(t.GetSetting("timelineResolutionWidth")),int(t.GetSetting("timelineResolutionHeight"))) ==
            (width,height) and not inventory(t),"Settings")
    guard(manager,ids)
    start=t.GetStartFrame()
    require(pool.AppendToTimeline([dict(mediaPoolItem=source,mediaType=2,trackIndex=1,
                                         recordFrame=start+count*48,startFrame=0,endFrame=100)]),"Tail fixture")
    titles=[Composition(f"Study {i+1}",start+i*48,start+i*48+44,.5,.5,
                        Stage("fade",0,9),Stage("fade",34,43)) for i in range(count)]
    job=Batch(app,ids,Journal(LOCAL/"jobs"))
    def render(clip,title):
        compile_motion(clip,title)
        verify_motion(clip,title)
    begin=perf_counter()
    def checkpoint():
        n=len(job.receipts)
        if n and n%10==0:
            print(n, round(perf_counter()-begin,3),flush=True)
        return (LOCAL/"cancel-benchmark").exists()
    done=job.run(titles,render,checkpoint)
    seconds=perf_counter()-begin
    guard(manager,ids)
    require(manager.SaveProject(),"Save failed")
    print(json.dumps(dict(width=width,count=len(job.receipts),seconds=seconds,complete=done)),flush=True)


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--create-lab-benchmark",type=int,required=True,choices=[10,30,50,100,300])
    parser.add_argument("--width",type=int,choices=[1920,3840],default=1920)
    args=parser.parse_args()
    benchmark(args.create_lab_benchmark,args.width)
