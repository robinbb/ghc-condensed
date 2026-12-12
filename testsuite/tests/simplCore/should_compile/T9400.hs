module T9400 (main) where
import System.IO (putStrLn)
import GHC.Base

str = "defg"

main :: IO ()
main = do
    case "abc" of
        (_x:_:xs) -> putStrLn xs
    case "" of
        [] -> putStrLn "x"
    case "ab" of
        (_x:_:[]) -> putStrLn "z"
    case str of
        (_x:xs) -> putStrLn xs
        _ -> error "main: unexpected value"
    case "\0abc" of
        (_x:xs) -> putStrLn xs
    case "zażółćz" of
        (_x:xs) -> putStrLn xs
