
module ShouldCompile where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a b = Foo { foo :: a -> b }

-- kind error in here
bar :: String -> (forall a . Foo a) -> IO ()
bar s _ = putStrLn s
