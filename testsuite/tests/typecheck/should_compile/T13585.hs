module T13585 where
import System.IO (IO, print)
import T13585b (extractZonedTime)

main :: IO ()
main = print extractZonedTime
