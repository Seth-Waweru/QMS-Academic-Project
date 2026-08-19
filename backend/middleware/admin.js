function requireAdmin(req,res,next){
  if(!["admin","administrator"].includes(String(req.user?.role_name||"").toLowerCase())) return res.status(403).json({error:"Administrator access is required"});
  next();
}
module.exports={requireAdmin};
