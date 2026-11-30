import Control.Monad ((>>))
import Prelude (fromInteger, negate)
import Data.Tuple (uncurry)
import Data.Function (($), (.))
import System.IO (print, putStrLn)
import Prelude (Double, Float, Fractional(fromRational, (/)), Num(abs),
                Real(toRational), RealFloat(decodeFloat, encodeFloat))
main = do
    -- NOTE: the `abs` is to compensate for WAY=optllvm
    --       having a positive sign for 0/0

    putStrLn "## Double ##"
    print $ idRational ( 1/0 :: Double)
    print $ idRational (-1/0 :: Double)
    print $ abs $ idRational ( 0/0 :: Double)
    print $ idReencode ( 1/0 :: Double)
    print $ idReencode (-1/0 :: Double)
    print $ abs $ idReencode ( 0/0 :: Double)

    putStrLn "## Float ##"
    print $ idRational ( 1/0 :: Float)
    print $ idRational (-1/0 :: Float)
    print $ abs $ idRational ( 0/0 :: Float)
    print $ idReencode ( 1/0 :: Float)
    print $ idReencode (-1/0 :: Float)
    print $ abs $ idReencode ( 0/0 :: Float)
  where
    idRational :: (Real a, Fractional a) => a -> a
    idRational = fromRational . toRational

    idReencode :: (RealFloat a) => a -> a
    idReencode = uncurry encodeFloat . decodeFloat
