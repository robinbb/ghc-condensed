{-# OPTIONS_GHC -Wincomplete-patterns #-}
module T19271 where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

data Roles = RolesUnsubscribed Bool
           | RolesPartner Int
           | RolesAnonymousClient Char
           | RolesAnonymousVendor ()

doingThing :: Roles -> ()
doingThing roles =
    case roles of
