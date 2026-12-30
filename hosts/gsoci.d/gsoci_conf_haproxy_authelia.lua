-- asks authelia to authorize the request, storing the answer for haproxy to enforce
core.register_action("authelia", { "http-req" }, function(txn)
  local response = core.httpclient():get({
    url = "http://authelia/api/authz/forward-auth",
    dst = "unix@/run/users/authelia.sock",
    headers = {
      ["cookie"] = { txn.f:req_fhdr("cookie") },
      ["x-forwarded-for"] = { txn.f:src() },
      ["x-forwarded-host"] = { txn.f:req_fhdr("host") },
      ["x-forwarded-method"] = { txn.f:method() },
      ["x-forwarded-proto"] = { "https" },
      ["x-forwarded-uri"] = { txn.f:pathq() },
    },
  })
  txn:set_var("txn.authelia_status", response.status)
  txn:set_var("txn.authelia_location", response.headers.location and response.headers.location[0])
end)
