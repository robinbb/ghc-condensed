-- Test that setting the TMP environment variable to a path with non-ASCII
-- characters works.
import System.IO (IO, putStrLn)
main :: IO ()
main = putStrLn "hello world"
