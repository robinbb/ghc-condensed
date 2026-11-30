{-# LANGUAGE FunctionalDependencies #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE StandaloneDeriving #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE UndecidableInstances #-}
{-# LANGUAGE ViewPatterns #-}

-- | Route data for a parameterized subsite used by
-- ParameterizedSubDispatch to test mkYesodSubDispatch.
module YesodCoreTest.ParameterizedSubDispatch.Data where

import Data.String (fromString)

import Prelude  -- prelude-imports: no dump; list the names by hand

import Yesod.Core

class ParamSubDispatchClass subsite master | subsite -> master where
  getDispatchValue :: subsite -> master -> String

data ParamSubDispatch subsite = ParamSubDispatch subsite

mkYesodSubData "(ParamSubDispatchClass subsite master) => ParamSubDispatch subsite" [parseRoutes|
/ ParamDispHomeR GET
/item/#Int ParamDispItemR GET
|]
