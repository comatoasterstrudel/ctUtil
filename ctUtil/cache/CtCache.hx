package ctUtil.cache;

/**
 * This class contains functions to cache audio and graphics (not yet)
 */
class CtCache {
    public static function cacheAudio(ids:Array<String>):Void{
        var audioToCache:Array<String> = [];

        for(audio in ids){
            if(audioToCache.contains(audio)){
                trace(["[CtCache] Duplicate audio found: " + audio]);
                continue;
            }
            if(!Assets.exists(audio)){
                trace("[CtCache] Can't find audio: " + audio);
                continue;
            }
            audioToCache.push(audio);
        }

        if(ids.length <= 0){
            trace("[CtCache] Can't cache " + audioToCache.length + " audios..");
        }

        trace("[CtCache] Caching audio list (" + audioToCache.length + ")");

        for(id in audioToCache){
            trace("[CtCache] Caching audio... " + id);
            FlxG.sound.cache(id);
            trace("[CtCache] Cached audio! " + id);
        }

        trace("[CtCache] Done Caching audio list (" + audioToCache.length + ")");
    }
}