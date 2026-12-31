--
--      Patricia Fasel
--      Los Alamos National Laboratory
--      1990 August
--
import Prelude
import  Pic
import Control.Exception(evaluate)
import Control.Monad(replicateM_)
import System.Environment(getArgs)
import NofibUtils (hash)

main = do
    (n:_) <- getArgs
    replicateM_ (read n) $ do
                (_:s:_) <- getArgs
                evaluate (hash (takeWhile ((/=) '\n') s ++ pic (read s)))
