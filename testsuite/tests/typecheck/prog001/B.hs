module B where
import Prelude
import A

newtype Val = Val [Int]

instance Matrix Bool Val where
  row = error "row: not implemented"
