module Main (main) where
import Prelude

-- More than stdout's buffer holds, so a write fails while this still runs.
main :: IO ()
main = mapM_ print [1 .. 10000 :: Int]
