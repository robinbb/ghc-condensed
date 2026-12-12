module M where

import Control.Monad ((>>), (>>=))

import Data.Function (flip, ($))
import Control.Monad (mapM_)
import Control.Applicative (Applicative(pure))
import Data.Int (Int)

import Control.Monad.ST
import Data.Array.ST
import Data.Array.Unboxed
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)

bfs :: Array Int [Int] -> ST s (STArray s Int ())
bfs g = do
    vis :: STArray s Int () <- newArray (bounds g) ()
    ch :: STArray s Int () <- newArray (bounds g) ()
    let go [] = pure () :: ST s ()
        go q = do
            flip mapM_ q $ \u -> do
                readArray vis (maybe (error "head: empty list") NE.head (NE.nonEmpty (g!u)))
                readArray ch u
                writeArray ch u ()
            go []
    go []
    pure ch
