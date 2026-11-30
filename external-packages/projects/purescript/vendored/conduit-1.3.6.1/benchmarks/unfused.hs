{-# LANGUAGE BangPatterns #-}
-- Compare low-level, fused, unfused, and partially fused
import Control.Monad (fail)
import Prelude (fromInteger, fromRational, negate)
import Data.List (concat, concatMap, filter, length, map, product, repeat,
                  replicate, reverse, scanl, sum, tail, take, unlines, zip,
                  (++))
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Either (Either(Left, Right), either)
import Data.Bool (Bool(True))
import Data.Function (const, flip, id, ($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>), (>>=)), mapM_, sequence_)
import Control.Applicative (Applicative(liftA2, pure, (*>), (<*>)))
import Data.Eq (Eq((==)))
import Data.Ord (Ord(min, (<=)))
import Data.Enum (Enum(enumFromTo))
import Data.Int (Int)
import Data.String (String)
import Data.Monoid (Monoid(mappend, mconcat))
import Text.Read (read)
import Text.Show (Show(show))
import System.IO (IO, putStr)
import Prelude (Integer, Integral(div, mod), Num((*), (+), (-)), even, odd,
                seq, subtract, undefined, ($!))
import Data.Conduit
import qualified Data.Conduit.List as CL
import Gauge.Main

-- | unfused
enumFromToC :: (Eq a, Monad m, Enum a) => a -> a -> ConduitT i a m ()
enumFromToC x0 y =
    loop x0
  where
    loop x
        | x == y = yield x
        | otherwise = yield x >> loop (succ x)
{-# INLINE enumFromToC #-}

-- | unfused
mapC :: Monad m => (a -> b) -> ConduitT a b m ()
mapC f = awaitForever $ yield . f
{-# INLINE mapC #-}

-- | unfused
foldC :: Monad m => (b -> a -> b) -> b -> ConduitT a o m b
foldC f =
    loop
  where
    loop !b = await >>= maybe (return b) (loop . f b)
{-# INLINE foldC #-}

main :: IO ()
main = defaultMain
    [ bench "low level" $ flip whnf upper0 $ \upper ->
        let loop x t
                | x > upper = t
                | otherwise = loop (x + 1) (t + ((x * 2) + 1))
         in loop 1 0
    , bench "completely fused" $ flip whnf upper0 $ \upper ->
              runConduitPure
            $ CL.enumFromTo 1 upper
           .| CL.map (* 2)
           .| CL.map (+ 1)
           .| CL.fold (+) 0
    , bench "runConduit, completely fused" $ flip whnf upper0 $ \upper ->
             runConduitPure
           $ CL.enumFromTo 1 upper
          .| CL.map (* 2)
          .| CL.map (+ 1)
          .| CL.fold (+) 0
    , bench "completely unfused" $ flip whnf upper0 $ \upper ->
              runConduitPure
            $ enumFromToC 1 upper
           .| mapC (* 2)
           .| mapC (+ 1)
           .| foldC (+) 0
    , bench "beginning fusion" $ flip whnf upper0 $ \upper ->
              runConduitPure
            $ (CL.enumFromTo 1 upper .| CL.map (* 2))
           .| mapC (+ 1)
           .| foldC (+) 0
    , bench "middle fusion" $ flip whnf upper0 $ \upper ->
              runConduitPure
            $ enumFromToC 1 upper
           .| (CL.map (* 2) .| CL.map (+ 1))
           .| foldC (+) 0
    , bench "ending fusion" $ flip whnf upper0 $ \upper ->
              runConduitPure
            $ enumFromToC 1 upper
           .| mapC (* 2)
           .| (CL.map (+ 1) .| CL.fold (+) 0)
    , bench "performance of CL.enumFromTo without fusion" $ flip whnf upper0 $ \upper ->
              runConduitPure
            $ CL.enumFromTo 1 upper
           .| mapC (* 2)
           .| (CL.map (+ 1) .| CL.fold (+) 0)
    ]
  where
    upper0 = 100000 :: Int
