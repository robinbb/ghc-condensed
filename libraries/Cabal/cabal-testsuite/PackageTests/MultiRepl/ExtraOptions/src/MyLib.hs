module MyLib (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand

#ifdef FOO
someFunc :: IO ()
someFunc = putStrLn "someFunc"
#endif
