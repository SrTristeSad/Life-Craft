"""Original procedural Life Craft sound effects; Python 3 + NumPy + FFmpeg."""
import argparse, json, subprocess, wave
from pathlib import Path
import numpy as np

RATE = 16000
SPECS = {"step_soft": .22, "step_hard": .19, "wood": .32, "metal": .48,
         "water": .44, "bird": .78, "insect": .65, "rain": 2.0,
         "chicken": .48, "cow": .92}

def generate(name, duration, seed):
    rng = np.random.default_rng(seed)
    t = np.arange(round(RATE * duration)) / RATE
    noise = rng.normal(0, 1, len(t))
    smooth = np.convolve(noise, np.ones(13)/13, mode="same")
    high = noise - smooth
    def tone(freq):
        return np.sin(2*np.pi*np.cumsum(np.broadcast_to(freq, t.shape))/RATE)
    def hit(decay):
        return np.exp(-decay*t)
    def pulse(center, width):
        return np.exp(-((t-center)/width)**2)
    if name == "step_soft":
        y = (.65*smooth + .08*high + .14*tone(75))*hit(19)
    elif name == "step_hard":
        y = (.26*high + .32*tone(135) + .18*tone(330))*hit(29)
    elif name == "wood":
        y = (.32*high + .45*smooth + .28*tone(155) + .10*tone(350))*hit(15)
    elif name == "metal":
        y = .15*high*hit(70)+(.27*tone(780)+.21*tone(1193)+.11*tone(1911))*hit(10)
    elif name == "water":
        y = (.35*high + .3*smooth)*(pulse(.07,.04)+.45*pulse(.19,.08)) + .12*tone(540+420*np.sin(17*t))*hit(8)
    elif name == "bird":
        y = (tone(2200+750*np.sin(22*t))+.16*tone(4400+1500*np.sin(22*t)))*(pulse(.12,.055)+pulse(.34,.06)+pulse(.58,.05))*.42
    elif name == "insect":
        y = (tone(3650)+.22*tone(4480))*.24*(pulse(.11,.05)+pulse(.29,.05)+pulse(.47,.05))
    elif name == "rain":
        y = .42*high + .28*smooth
        for k in range(30):
            center=rng.uniform(.08,duration-.08)
            y += rng.uniform(.04,.13)*pulse(center,.008)*tone(rng.uniform(450,1300))
    elif name == "chicken":
        y = (.5*tone(590+260*np.sin(18*t))+.15*tone(1180+520*np.sin(18*t))+.11*high)*(pulse(.10,.045)+.7*pulse(.27,.055))
    elif name == "cow":
        freq=125-38*t/duration+8*np.sin(14*t)
        y=(.48*tone(freq)+.24*tone(freq*2)+.10*tone(freq*3)+.07*smooth)*pulse(.40,.29)
    else:
        raise ValueError(name)
    fade = min(len(y)//4, round(RATE*(.018 if name=="rain" else .008)))
    ramp = np.linspace(0,1,fade)
    y[:fade] *= ramp
    y[-fade:] *= ramp[::-1]
    return (.68*y/max(np.max(np.abs(y)),1e-9)).astype(np.float64)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    report={}
    for index,(name,duration) in enumerate(SPECS.items()):
        y=generate(name,duration,7201+index)
        wav=args.output/(name+".wav")
        ogg=args.output/("lifecraft_"+name+".ogg")
        with wave.open(str(wav),"wb") as out:
            out.setparams((1,2,RATE,0,"NONE","not compressed"))
            out.writeframes((y*32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg","-v","error","-y","-i",str(wav),"-map_metadata","-1","-c:a","libvorbis","-q:a","0",str(ogg)],check=True)
        wav.unlink()
        meta=json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",str(ogg)]))["streams"][0]
        decoded=np.frombuffer(subprocess.check_output(["ffmpeg","-v","error","-i",str(ogg),"-f","f32le","-acodec","pcm_f32le","-"]),dtype="<f4")
        assert meta["codec_name"]=="vorbis" and meta["channels"]==1 and abs(float(meta["duration"])-duration)<.03
        assert len(decoded)>0 and np.max(np.abs(decoded))<1 and np.max(np.abs(decoded))>.03
        report[name]={"seconds":float(meta["duration"]),"bytes":ogg.stat().st_size,"peak":round(float(np.max(np.abs(decoded))),3),"loop":name=="rain"}
    print(json.dumps(report,indent=2))
if __name__=="__main__":
    main()
