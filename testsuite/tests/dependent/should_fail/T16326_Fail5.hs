module T16326_Fail5 where

import Prelude  -- prelude-imports: no dump; list the names by hand

isJust :: Maybe a -> Bool
isJust (Nothing :: forall a -> Maybe a) = False
isJust (Just _)                         = True
