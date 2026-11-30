#!/usr/local/bin/runhaskell

\begin{code}
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Distribution.Simple
main = defaultMainWithHooks autoconfUserHooks
\end{code}
