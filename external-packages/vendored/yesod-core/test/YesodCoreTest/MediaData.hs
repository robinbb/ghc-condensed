{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}

module YesodCoreTest.MediaData where

import Data.String (fromString)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Yesod.Core

data Y = Y
mkYesodData "Y" [parseRoutes|
/ RootR GET
/static StaticR !IGNORED GET !alsoIgnored
|]
