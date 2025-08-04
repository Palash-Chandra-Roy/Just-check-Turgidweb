import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SubscriptionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Subscriptions'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('subscriptions').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          var subscriptions = snapshot.data!.docs;
          return ListView.builder(
            itemCount: subscriptions.length,
            itemBuilder: (context, index) {
              var subscription = subscriptions[index];
              return ListTile(
                title: Text(subscription['plan_name']),
                subtitle: Text('Amount: ${subscription['amount']} | Duration: ${subscription['duration']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit),
                      onPressed: () => _openSubscriptionModal(context, subscription),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () => _deleteSubscription(subscription.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openSubscriptionModal(context, null),
        child: Icon(Icons.add),
      ),
    );
  }

  void _openSubscriptionModal(BuildContext context, QueryDocumentSnapshot? subscription) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SubscriptionForm(subscription: subscription);
      },
    );
  }

  void _deleteSubscription(String id) {
    FirebaseFirestore.instance.collection('subscriptions').doc(id).delete();
  }
}

class SubscriptionForm extends StatefulWidget {
  final QueryDocumentSnapshot? subscription;

  SubscriptionForm({this.subscription});

  @override
  _SubscriptionFormState createState() => _SubscriptionFormState();
}

class _SubscriptionFormState extends State<SubscriptionForm> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _durationValueController = TextEditingController();
  final _planNameController = TextEditingController();
  String _durationUnit = 'days';

  @override
  void initState() {
    super.initState();
    if (widget.subscription != null) {
      _amountController.text = widget.subscription!['amount'];
      var durationParts = widget.subscription!['duration'].split(' ');
      _durationValueController.text = durationParts[0];
      _durationUnit = durationParts[1];
      _planNameController.text = widget.subscription!['plan_name'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value!.isEmpty) {
                  return 'Please enter an amount';
                }
                return null;
              },
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationValueController,
                    decoration: InputDecoration(labelText: 'Duration Value'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return 'Please enter a duration';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 10),
                DropdownButton<String>(
                  value: _durationUnit,
                  items: ['days', 'months', 'years'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _durationUnit = newValue!;
                    });
                  },
                ),
              ],
            ),
            TextFormField(
              controller: _planNameController,
              decoration: InputDecoration(labelText: 'Plan Name'),
              validator: (value) {
                if (value!.isEmpty) {
                  return 'Please enter a plan name';
                }
                return null;
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _saveSubscription();
                  Navigator.pop(context);
                }
              },
              child: Text('Save Subscription'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveSubscription() {
    final data = {
      'amount': _amountController.text,
      'duration': '${_durationValueController.text} $_durationUnit',
      'plan_name': _planNameController.text,
    };

    if (widget.subscription != null) {
      FirebaseFirestore.instance.collection('subscriptions').doc(widget.subscription!.id).update(data);
    } else {
      FirebaseFirestore.instance.collection('subscriptions').doc(_planNameController.text).set(data);
    }
  }
}
