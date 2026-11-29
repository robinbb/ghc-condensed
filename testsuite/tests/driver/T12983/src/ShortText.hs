module ShortText where

import Prelude  -- prelude-imports: no dump; list the names by hand

data ShortText = ShortText String

toString :: ShortText -> String
toString (ShortText s) = s
