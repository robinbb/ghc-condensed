module Lib ( libFun, unusedLib ) where
import Prelude  -- prelude-imports: no dump; list the names by hand

libFun :: String -> String
libFun str = "I am the " ++ str ++ "!"


-- Just something that causes GHC to emit a warning: a missing signature,
-- since an unused or a partial definition is an error with this compiler
unusedLib x = x + (1 :: Int)
