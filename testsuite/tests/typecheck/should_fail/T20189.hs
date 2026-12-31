module T20189 where

import Prelude

y :: (t ~ (forall x . Show x => x -> IO ())) => t
y = _

