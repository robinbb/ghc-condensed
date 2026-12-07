module T9400 (main) where
import System.IO (putStrLn)
import GHC.Base

str = "defg"

main :: IO ()
main = do
    case "abc" of
        (x:y:xs) -> putStrLn xs
    case "" of
        [] -> putStrLn "x"
    case "ab" of
        (x:y:[]) -> putStrLn "z"
    case str of
        (x:xs) -> putStrLn xs
        _ -> error "main: unexpected value"
    case "\0abc" of
        (x:xs) -> putStrLn xs
    case "zażółćz" of
        (x:xs) -> putStrLn xs
