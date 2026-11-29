module B where
import Data.Bool (Bool)
import Data.Int (Int)
import A

newtype Val = Val [Int]

instance Matrix Bool Val
