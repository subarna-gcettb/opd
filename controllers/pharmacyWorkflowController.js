const workflow = require('../services/pharmacyWorkflowService');
const pharmacy = require('../services/pharmacyService');
const AppError = require('../utils/AppError');

async function patientSearch(req,res,next){try{res.json({ok:true,items:await workflow.searchPatients(req.user.id,req.query.q)});}catch(e){next(e);}}
async function medicineSearch(req,res,next){try{res.json({ok:true,items:await workflow.searchMedicines(req.user.id,req.query.q)});}catch(e){next(e);}}
async function batchLookup(req,res,next){try{res.json({ok:true,items:await workflow.medicineBatches(req.user.id,req.params.medicineId)});}catch(e){next(e);}}
async function updateMedicine(req,res,next){try{await workflow.updateMedicine(req.user.id,req.params.id,req.body);req.flash('success','Medicine updated.');res.redirect('/pharmacy/inventory');}catch(e){if(e instanceof AppError){req.flash('errors',[{message:e.message}]);return res.redirect('/pharmacy/inventory');}next(e);}}
async function deactivateMedicine(req,res,next){try{await workflow.setMedicineActive(req.user.id,req.params.id,false);req.flash('success','Medicine deactivated.');res.redirect('/pharmacy/inventory');}catch(e){if(e instanceof AppError){req.flash('errors',[{message:e.message}]);return res.redirect('/pharmacy/inventory');}next(e);}}
async function activateMedicine(req,res,next){try{await workflow.setMedicineActive(req.user.id,req.params.id,true);req.flash('success','Medicine activated.');res.redirect('/pharmacy/inventory');}catch(e){if(e instanceof AppError){req.flash('errors',[{message:e.message}]);return res.redirect('/pharmacy/inventory');}next(e);}}
async function saleReturn(req,res,next){try{const result=await workflow.saleReturn(req.user.id,req.params.id,{...req.body,items:JSON.parse(req.body.itemsJson||'[]')});req.flash('success','Sales return '+result.returnNumber+' posted.');res.redirect('/pharmacy/sales/'+req.params.id);}catch(e){if(e instanceof AppError){req.flash('errors',[{message:e.message}]);return res.redirect('/pharmacy/sales/'+req.params.id);}next(e);}}
async function purchaseReturn(req,res,next){try{const result=await workflow.purchaseReturn(req.user.id,req.params.id,{...req.body,items:JSON.parse(req.body.itemsJson||'[]')});req.flash('success','Purchase return '+result.returnNumber+' posted.');res.redirect('/pharmacy/purchases/new');}catch(e){if(e instanceof AppError){req.flash('errors',[{message:e.message}]);return res.redirect('/pharmacy/purchases/new');}next(e);}}
module.exports={patientSearch,medicineSearch,batchLookup,updateMedicine,deactivateMedicine,activateMedicine,saleReturn,purchaseReturn};
