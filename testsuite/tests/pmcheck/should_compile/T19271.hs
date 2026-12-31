module T19271 where

import Prelude

data Roles = RolesUnsubscribed Bool
           | RolesPartner Int
           | RolesAnonymousClient Char
           | RolesAnonymousVendor ()

doingThing :: Roles -> ()
doingThing roles =
    case roles of
