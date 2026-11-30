module Twitter.Options (module Twitter.Options) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Aeson

twitterOptions :: Options
twitterOptions = defaultOptions
    { fieldLabelModifier = \x -> case x of
        "id_" -> "id"
        _     -> x
    }
