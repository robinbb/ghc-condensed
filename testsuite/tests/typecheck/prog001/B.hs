module B where
import Prelude (error)
import Data.Bool (Bool)
import Data.Int (Int)
import A

newtype Val = Val [Int]

instance Matrix Bool Val where
  row = error "row: not implemented"
