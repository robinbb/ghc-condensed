module Test.Progress(main) where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger, fromRational, maybe, error)

import Data.List (all, drop, map, scanl, zip, zipWith, (++))
import Data.Function (($), (.))
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq((==)))
import Data.Ord (Ord(max, min, (<=), (>)))
import Data.Int (Int)
import Data.Monoid (Monoid(mempty))
import System.IO (IO)
import Prelude (Double, Fractional((/)), Num(abs, (*), (+), (-)),
                RealFloat(isNaN), RealFrac(round), fromIntegral)

import Development.Shake.Internal.Progress
import Development.Shake.Internal.Options
import Test.Type
import System.Directory.Extra
import System.FilePath
import General.Extra
import qualified Data.List.NonEmpty as NE


main = testBuild test $ pure ()


-- | Given a list of todo times, get out a list of how long is predicted
prog = progEx 10000000000000000


progEx :: Double -> [Double] -> IO [Double]
progEx mxDone todo = do
    let resolution = 10000 -- Use resolution to get extra detail on the numbers
    let done = scanl (+) 0 $ map (min mxDone . max 0) $ zipWith (-) todo (tailErr todo)
    let res = progressReplay $ zip (map (*resolution) [1..]) $ tailErr $ zipWith (\t d -> mempty{timeBuilt=d*resolution,timeTodo=(t*resolution,0)}) todo done
    pure $ (0/0) : map ((/ resolution) . actualSecs) res


test build = do
    -- perfect functions should match perfectly
    xs <- prog [10,9..1]
    drop 2 xs === [8,7..1]
    xs' <- prog $ map (*5) [10,9..1]
    drop 2 xs' === [8,7..1]
    xs'' <- prog $ map (*0.2) [10,9..1]
    let dp3 x = fromIntegral (round $ x * 1000 :: Int) / 1000
    map dp3 (drop 2 xs'') === [8,7..1]

    -- The properties below this line could be weakened

    -- increasing functions can't match
    xs1 <- prog [5,6,7]
    maybe (error "last: empty list") NE.last (NE.nonEmpty xs1) === 7

    -- the first value must be plausible, or missing
    xs2 <- prog [187]
    assertBool (isNaN $ headErr xs2) "No first value"

    -- desirable properties, could be weakened
    xs3 <- progEx 2 $ 100:map (*2) [10,9..1]
    drop 5 xs3 === [6,5..1]
    xs4 <- progEx 1 [10,9,100,8,7,6,5,4,3,2,1]
    assertBool (all ((<= 1.5) . abs) $ zipWith (-) (drop 5 xs4) [6,5..1]) "Close"

    -- if no progress is made, don't keep the time going up
    xs5 <- prog [10,9,8,7,7,7,7,7]
    drop 5 xs5 === [7,7,7]

    -- if the work rate changes, should somewhat reflect that
    xs6 <- prog [10,9,8,7,6.5,6,5.5,5]
    assertBool (maybe (error "last: empty list") NE.last (NE.nonEmpty xs6) > 7.1) "Some discounting (factor=0 would give 7)"

    xs7 <- listFiles $ shakeRoot </> "src/Test/Progress"
    build $ ["--progress=replay=" ++ x | x <- xs7, takeExtension x == ".prog"] ++
            ["--no-report","--report=-","--report=" ++ "progress.html"]
