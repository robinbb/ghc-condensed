This should not compile:

\end{code}

> module T8430 where
> import Data.Eq ((==))
> import Control.Monad (fail, (>>=), (>>))
> import Prelude (fromInteger, fromRational, negate)
> import Prelude  -- prelude-imports: no dump; list the names by hand
> main = putStr "a"
