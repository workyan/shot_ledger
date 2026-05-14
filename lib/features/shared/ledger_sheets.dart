import 'package:flutter/material.dart';

import '../../models/client.dart';
import '../../models/ledger_drafts.dart';
import '../../models/order.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../widgets/ledger_ui.dart';

Future<void> showClientEditorSheet(
  BuildContext context, {
  Client? initialClient,
  required Future<void> Function(ClientDraft draft) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _ClientEditorSheet(
        initialClient: initialClient,
        onSubmit: onSubmit,
      );
    },
  );
}

Future<void> showOrderEditorSheet(
  BuildContext context, {
  Order? initialOrder,
  String? preferredClientId,
  required List<Client> clients,
  required Future<void> Function(OrderDraft draft) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _OrderEditorSheet(
        initialOrder: initialOrder,
        preferredClientId: preferredClientId,
        clients: clients,
        onSubmit: onSubmit,
      );
    },
  );
}

Future<void> showPaymentEntrySheet(
  BuildContext context, {
  required Order order,
  required Future<void> Function(int amount) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _PaymentEntrySheet(order: order, onSubmit: onSubmit),
  );
}

Future<void> showQuotePreviewSheet(
  BuildContext context, {
  required List<Order> orders,
  required List<Client> clients,
  required Future<void> Function(Order order, Client client) onExportQuote,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _QuotePreviewSheet(
      orders: orders,
      clients: clients,
      onExportQuote: onExportQuote,
    ),
  );
}

class _ClientEditorSheet extends StatefulWidget {
  const _ClientEditorSheet({required this.onSubmit, this.initialClient});

  final Client? initialClient;
  final Future<void> Function(ClientDraft draft) onSubmit;

  @override
  State<_ClientEditorSheet> createState() => _ClientEditorSheetState();
}

class _ClientEditorSheetState extends State<_ClientEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nicknameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _wechatController;
  late final TextEditingController _sourceController;
  late final TextEditingController _noteController;
  late DateTime _lastContactAt;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final client = widget.initialClient;
    _nameController = TextEditingController(text: client?.name ?? '');
    _nicknameController = TextEditingController(text: client?.nickname ?? '');
    _phoneController = TextEditingController(text: client?.phone ?? '');
    _wechatController = TextEditingController(text: client?.wechat ?? '');
    _sourceController = TextEditingController(text: client?.source ?? '');
    _noteController = TextEditingController(text: client?.note ?? '');
    _lastContactAt = client?.lastContactAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    _phoneController.dispose();
    _wechatController.dispose();
    _sourceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialClient != null;

    return _SheetFrame(
      title: isEditing ? '编辑客户' : '新增客户',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LabeledField(
              label: '姓名',
              child: TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：陈雨'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '昵称',
              child: TextFormField(
                controller: _nicknameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：雨雨'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '手机',
              child: TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：13800001234'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '微信',
              child: TextFormField(
                controller: _wechatController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：chenyu.studio'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '来源',
              child: TextFormField(
                controller: _sourceController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：小红书私信'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '备注',
              child: TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: '记录拍摄风格偏好、交付要求等'),
                validator: _requiredValidator,
              ),
            ),
            _DateActionTile(
              label: '最近联系',
              value: formatDate(_lastContactAt),
              icon: Icons.schedule_rounded,
              onTap: () async {
                final nextDate = await showDatePicker(
                  context: context,
                  initialDate: _lastContactAt,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2032),
                );
                if (nextDate == null) {
                  return;
                }
                setState(() => _lastContactAt = nextDate);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: Text(
                  _isSubmitting ? '保存中...' : (isEditing ? '保存修改' : '创建客户'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    await widget.onSubmit(
      ClientDraft(
        name: _nameController.text.trim(),
        nickname: _nicknameController.text.trim(),
        phone: _phoneController.text.trim(),
        wechat: _wechatController.text.trim(),
        source: _sourceController.text.trim(),
        note: _noteController.text.trim(),
        lastContactAt: _lastContactAt,
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _OrderEditorSheet extends StatefulWidget {
  const _OrderEditorSheet({
    required this.clients,
    required this.onSubmit,
    this.initialOrder,
    this.preferredClientId,
  });

  final Order? initialOrder;
  final String? preferredClientId;
  final List<Client> clients;
  final Future<void> Function(OrderDraft draft) onSubmit;

  @override
  State<_OrderEditorSheet> createState() => _OrderEditorSheetState();
}

class _OrderEditorSheetState extends State<_OrderEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _serviceTypeController;
  late final TextEditingController _locationController;
  late final TextEditingController _totalPriceController;
  late final TextEditingController _depositAmountController;
  late final TextEditingController _paidAmountController;
  late final TextEditingController _noteController;
  late String _clientId;
  late OrderStatus _status;
  late DateTime _shootAt;
  late DateTime _deliveryDueAt;
  late DateTime _balanceDueAt;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final order = widget.initialOrder;
    _clientId =
        order?.clientId ?? widget.preferredClientId ?? widget.clients.first.id;
    _status = order?.status ?? OrderStatus.waitingDeposit;
    _shootAt = order?.shootAt ?? DateTime.now().add(const Duration(days: 1));
    _deliveryDueAt =
        order?.deliveryDueAt ?? DateTime.now().add(const Duration(days: 7));
    _balanceDueAt = order?.balanceDueAt ?? _shootAt;
    _titleController = TextEditingController(text: order?.title ?? '');
    _serviceTypeController = TextEditingController(
      text: order?.serviceType ?? '',
    );
    _locationController = TextEditingController(text: order?.location ?? '');
    _totalPriceController = TextEditingController(
      text: order?.totalPrice.toString() ?? '',
    );
    _depositAmountController = TextEditingController(
      text: order?.depositAmount.toString() ?? '',
    );
    _paidAmountController = TextEditingController(
      text: order?.paidAmount.toString() ?? '',
    );
    _noteController = TextEditingController(text: order?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _serviceTypeController.dispose();
    _locationController.dispose();
    _totalPriceController.dispose();
    _depositAmountController.dispose();
    _paidAmountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialOrder != null;

    return _SheetFrame(
      title: isEditing ? '编辑订单' : '新增订单',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _LabeledField(
              label: '客户',
              child: DropdownButtonFormField<String>(
                initialValue: _clientId,
                items: widget.clients
                    .map(
                      (client) => DropdownMenuItem<String>(
                        value: client.id,
                        child: Text(client.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _clientId = value);
                  }
                },
                decoration: const InputDecoration(),
              ),
            ),
            _LabeledField(
              label: '订单标题',
              child: TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：亲子写真套餐'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '服务类型',
              child: TextFormField(
                controller: _serviceTypeController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：婚礼跟拍'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '拍摄地点',
              child: TextFormField(
                controller: _locationController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: '例如：共青森林公园'),
                validator: _requiredValidator,
              ),
            ),
            _LabeledField(
              label: '订单状态',
              child: DropdownButtonFormField<OrderStatus>(
                initialValue: _status,
                items: OrderStatus.values
                    .map(
                      (status) => DropdownMenuItem<OrderStatus>(
                        value: status,
                        child: Text(status.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
                decoration: const InputDecoration(),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: '总价',
                    child: TextFormField(
                      controller: _totalPriceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '3280'),
                      validator: _amountValidator,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LabeledField(
                    label: '定金',
                    child: TextFormField(
                      controller: _depositAmountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '1000'),
                      validator: _amountValidator,
                    ),
                  ),
                ),
              ],
            ),
            _LabeledField(
              label: '已收金额',
              child: TextFormField(
                controller: _paidAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '1200'),
                validator: _amountValidator,
              ),
            ),
            _LabeledField(
              label: '备注',
              child: TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(hintText: '记录交付要求、器材安排等'),
                validator: _requiredValidator,
              ),
            ),
            _DateActionTile(
              label: '拍摄时间',
              value: formatDateTime(_shootAt),
              icon: Icons.event_available_rounded,
              onTap: () async {
                final nextDateTime = await _pickDateTime(context, _shootAt);
                if (nextDateTime != null) {
                  setState(() {
                    _shootAt = nextDateTime;
                    if (_balanceDueAt.isBefore(_shootAt)) {
                      _balanceDueAt = _shootAt;
                    }
                  });
                }
              },
            ),
            _DateActionTile(
              label: '尾款到期',
              value: formatDate(_balanceDueAt),
              icon: Icons.payments_outlined,
              onTap: () async {
                final nextDate = await showDatePicker(
                  context: context,
                  initialDate: _balanceDueAt,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2032),
                );
                if (nextDate != null) {
                  setState(() => _balanceDueAt = nextDate);
                }
              },
            ),
            _DateActionTile(
              label: '交付截止',
              value: formatDate(_deliveryDueAt),
              icon: Icons.inventory_2_outlined,
              onTap: () async {
                final nextDate = await showDatePicker(
                  context: context,
                  initialDate: _deliveryDueAt,
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2032),
                );
                if (nextDate != null) {
                  setState(() => _deliveryDueAt = nextDate);
                }
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                child: Text(
                  _isSubmitting ? '保存中...' : (isEditing ? '保存修改' : '创建订单'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final totalPrice = int.parse(_totalPriceController.text.trim());
    final depositAmount = int.parse(_depositAmountController.text.trim());
    final paidAmount = int.parse(_paidAmountController.text.trim());

    if (depositAmount > totalPrice || paidAmount > totalPrice) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('金额不能超过订单总价')));
      return;
    }

    setState(() => _isSubmitting = true);
    await widget.onSubmit(
      OrderDraft(
        clientId: _clientId,
        title: _titleController.text.trim(),
        serviceType: _serviceTypeController.text.trim(),
        location: _locationController.text.trim(),
        shootAt: _shootAt,
        deliveryDueAt: _deliveryDueAt,
        balanceDueAt: _balanceDueAt,
        totalPrice: totalPrice,
        depositAmount: depositAmount,
        paidAmount: paidAmount,
        status: _status,
        note: _noteController.text.trim(),
      ),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _PaymentEntrySheet extends StatefulWidget {
  const _PaymentEntrySheet({required this.order, required this.onSubmit});

  final Order order;
  final Future<void> Function(int amount) onSubmit;

  @override
  State<_PaymentEntrySheet> createState() => _PaymentEntrySheetState();
}

class _PaymentEntrySheetState extends State<_PaymentEntrySheet> {
  late final TextEditingController _amountController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final defaultAmount = widget.order.balanceAmount > 0
        ? widget.order.balanceAmount
        : widget.order.totalPrice;
    _amountController = TextEditingController(text: '$defaultAmount');
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: '登记收款',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LedgerSection(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.order.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '总价 ${formatCurrency(widget.order.totalPrice)} · 已收 ${formatCurrency(widget.order.paidAmount)} · 待收 ${formatCurrency(widget.order.balanceAmount)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          _LabeledField(
            label: '本次收款金额',
            child: TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '输入收款金额'),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: Text(_isSubmitting ? '保存中...' : '确认入账'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入有效金额')));
      return;
    }

    setState(() => _isSubmitting = true);
    await widget.onSubmit(amount);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _QuotePreviewSheet extends StatefulWidget {
  const _QuotePreviewSheet({
    required this.orders,
    required this.clients,
    required this.onExportQuote,
  });

  final List<Order> orders;
  final List<Client> clients;
  final Future<void> Function(Order order, Client client) onExportQuote;

  @override
  State<_QuotePreviewSheet> createState() => _QuotePreviewSheetState();
}

class _QuotePreviewSheetState extends State<_QuotePreviewSheet> {
  late String _selectedOrderId;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    final sortedOrders = [...widget.orders]
      ..sort((a, b) => a.shootAt.compareTo(b.shootAt));
    _selectedOrderId = sortedOrders.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.orders.firstWhere(
      (item) => item.id == _selectedOrderId,
    );
    final client = widget.clients.firstWhere(
      (item) => item.id == order.clientId,
    );

    return _SheetFrame(
      title: '报价预览',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LabeledField(
            label: '选择订单',
            child: DropdownButtonFormField<String>(
              initialValue: _selectedOrderId,
              items: widget.orders
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item.id,
                      child: Text(item.title),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedOrderId = value);
                }
              },
              decoration: const InputDecoration(),
            ),
          ),
          LedgerSection(
            margin: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  '${client.name} · ${order.serviceType}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: LedgerInfoRow(
                        label: '拍摄时间',
                        value: formatDateTime(order.shootAt),
                      ),
                    ),
                    Expanded(
                      child: LedgerInfoRow(
                        label: '拍摄地点',
                        value: order.location,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: LedgerInfoRow(
                        label: '套餐总价',
                        value: formatCurrency(order.totalPrice),
                      ),
                    ),
                    Expanded(
                      child: LedgerInfoRow(
                        label: '建议定金',
                        value: formatCurrency(order.depositAmount),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('备注说明', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                Text(order.note, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isExporting
                  ? null
                  : () async {
                      setState(() => _isExporting = true);
                      await widget.onExportQuote(order, client);
                      if (mounted) {
                        setState(() => _isExporting = false);
                      }
                    },
              child: Text(_isExporting ? '导出中...' : '导出 PDF 报价单'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 40, 12, bottomInset + 12),
      child: Material(
        color: Colors.transparent,
        child: LedgerSection(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _DateActionTile extends StatelessWidget {
  const _DateActionTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.canvasWarm,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.lineSoft),
          ),
          child: Row(
            children: [
              LedgerIconBubble(
                icon: icon,
                backgroundColor: AppColors.accentSoft,
                iconColor: AppColors.accentDeep,
                size: 36,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(value, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}

String? _requiredValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '此项必填';
  }
  return null;
}

String? _amountValidator(String? value) {
  if (value == null || value.trim().isEmpty) {
    return '请输入金额';
  }
  final amount = int.tryParse(value.trim());
  if (amount == null || amount < 0) {
    return '请输入有效数字';
  }
  return null;
}

Future<DateTime?> _pickDateTime(
  BuildContext context,
  DateTime initialValue,
) async {
  final date = await showDatePicker(
    context: context,
    initialDate: initialValue,
    firstDate: DateTime(2024),
    lastDate: DateTime(2032),
  );
  if (date == null || !context.mounted) {
    return null;
  }

  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initialValue),
  );
  if (time == null) {
    return null;
  }

  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
